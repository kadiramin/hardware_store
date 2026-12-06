class Order < ApplicationRecord
  PAYMENT_TYPES = %w[full credit].freeze
  STATUSES = %w[draft confirmed fulfilled cancelled].freeze
  PAYMENT_STATUSES = %w[unpaid partial paid].freeze

  belongs_to :customer, optional: true
  belongs_to :currency
  belongs_to :user, optional: true

  has_many :order_items, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :customer_returns, dependent: :restrict_with_error
  has_many :return_items, through: :customer_returns

  attr_accessor :walk_in_customer_name, :walk_in_customer_phone, :number_prefix

  accepts_nested_attributes_for :order_items,
                                allow_destroy: true,
                                reject_if: :reject_order_item?

  before_validation :assign_identifiers, on: :create
  before_validation :create_walk_in_customer, on: :create
  before_validation :calculate_totals

  validates :order_number, presence: true, uniqueness: true
  validates :order_date, presence: true
  validates :payment_type, inclusion: { in: PAYMENT_TYPES }
  validates :status, inclusion: { in: STATUSES }
  validates :payment_status, inclusion: { in: PAYMENT_STATUSES }
  validates :discount_amount,
            numericality: { greater_than_or_equal_to: 0 }
  validates :tax_amount,
            numericality: { greater_than_or_equal_to: 0 }
  validates :amount_paid,
            numericality: { greater_than_or_equal_to: 0 }
  validates :refunded_amount,
            numericality: { greater_than_or_equal_to: 0 }

  validate :due_date_must_be_valid
  validate :must_have_at_least_one_item
  validate :walk_in_customer_required_if_no_customer

  scope :search, lambda { |query|
    next all if query.blank?

    pattern = "%#{sanitize_sql_like(query.to_s.strip)}%"

    joins(:customer).where(
      <<~SQL.squish,
        orders.order_number ILIKE :q OR
        orders.reference_number ILIKE :q OR
        customers.full_name ILIKE :q OR
        customers.full_name_ar ILIKE :q OR
        customers.phone ILIKE :q
      SQL
      q: pattern
    )
  }

  scope :recent, -> { order(order_date: :desc, created_at: :desc) }
  scope :open_credit, lambda {
    where(payment_type: "credit")
      .where.not(status: "cancelled")
      .where("balance_due > 0")
  }

  def full_payment?
    payment_type == "full"
  end

  def payment_type_label
    full_payment? ? I18n.t("status.full_payment") : I18n.t("status.credit")
  end

  def status_label
    I18n.t("order_statuses.#{status}", default: status.humanize)
  end

  def payment_status_label
    I18n.t("payment_statuses.#{payment_status}", default: payment_status.humanize)
  end

  def credit?
    payment_type == "credit"
  end

  def cancelled?
    status == "cancelled"
  end

  def fulfilled?
    status == "fulfilled"
  end

  def can_fulfill?
    !cancelled? && !fulfilled? && order_items.any?
  end

  def status_badge_class
    case status
    when "draft" then "badge-neutral"
    when "confirmed" then "badge-info"
    when "fulfilled" then "badge-success"
    when "cancelled" then "badge-danger"
    else "badge-neutral"
    end
  end

  def payment_badge_class
    case payment_status
    when "paid" then "badge-success"
    when "partial" then "badge-warning"
    when "unpaid" then "badge-danger"
    else "badge-neutral"
    end
  end

  def items_quantity
    order_items.sum(:quantity)
  end

  def net_total
    [ total.to_d - refunded_amount.to_d, 0 ].max
  end

  def net_paid
    [ amount_paid.to_d - refunded_amount.to_d, 0 ].max
  end

  def refundable_total
    [ total.to_d - refunded_amount.to_d, 0 ].max
  end

  def refunded?
    refunded_amount.to_d.positive?
  end

  def recalculate_payments!
    if full_payment?
      self.amount_paid = total
    else
      self.amount_paid = payments.sum(:amount)
    end

    refresh_payment_fields!
    save!(validate: false)
  end

  def refresh_payment_fields!
    self.amount_paid = [ amount_paid.to_d, total.to_d ].min
    self.balance_due = [ total.to_d - amount_paid.to_d, 0 ].max

    self.payment_status =
      if balance_due <= 0
        "paid"
      elsif amount_paid.positive?
        "partial"
      else
        "unpaid"
      end
  end

  def customer_display_name
    return walk_in_customer_name if customer_id.blank? && walk_in_customer_name.present?

    customer&.full_name || I18n.t("labels.walk_in_customer")
  end

  private

  def assign_identifiers
    self.order_number ||= OrderNumberGenerator.generate(
      order_date || Date.current,
      prefix: number_prefix.presence || "ORD"
    )
    self.reference_number = order_number if reference_number.blank?
  end

  def calculate_totals
    items_total = order_items
                  .reject(&:marked_for_destruction?)
                  .sum { |item| item.quantity.to_d * item.unit_price.to_d }

    self.subtotal = items_total.round(2)
    self.total = (subtotal - discount_amount.to_d + tax_amount.to_d).round(2)
    self.total = 0.to_d if total.negative?

    if full_payment?
      self.amount_paid = total
    elsif persisted?
      self.amount_paid = payments.sum(:amount)
    end

    refresh_payment_fields!
  end

  def reject_order_item?(attributes)
    attributes["product_unit_id"].blank? ||
      attributes["quantity"].blank? ||
      attributes["quantity"].to_d <= 0
  end

  def must_have_at_least_one_item
    return if order_items.reject(&:marked_for_destruction?).any?

    errors.add(:base, "Add at least one product to the order")
  end

  def due_date_must_be_valid
    return if due_date.blank?

    if order_date.present? && due_date < order_date
      errors.add(:due_date, "cannot be before the order date")
    end
  end

  private

  def create_walk_in_customer
    return if customer_id.present?
    return if walk_in_customer_name.blank?

    self.customer = Customer.find_or_create_by!(
      phone: walk_in_customer_phone.presence || "0000000000"
    ) do |c|
      c.full_name = walk_in_customer_name
      c.customer_number = assign_customer_number
      c.active = true
      c.credit_limit = 0
      c.opening_balance = 0
    end
  end

  def walk_in_customer_required_if_no_customer
    return if customer_id.present?
    return if walk_in_customer_name.present?

    errors.add(:base, "Select a customer or enter a walk-in customer name")
  end

  def assign_customer_number
    next_id = self.class.maximum(:id).to_i + 1
    loop do
      candidate = format("WALK-%05d", next_id)
      break candidate unless Customer.exists?(customer_number: candidate)

      next_id += 1
    end
  end
end
