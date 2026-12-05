class CustomerReturn < ApplicationRecord
  REFUND_METHODS = %w[cash card bank_transfer store_credit].freeze

  belongs_to :order
  belongs_to :user

  has_many :return_items, dependent: :destroy, inverse_of: :customer_return
  has_many :order_items, through: :return_items

  accepts_nested_attributes_for :return_items,
                                allow_destroy: true,
                                reject_if: :reject_return_item?

  before_validation :assign_return_number, on: :create

  validates :return_number, presence: true, uniqueness: true
  validates :reason, presence: true, length: { maximum: 500 }
  validates :refund_method, inclusion: { in: REFUND_METHODS }
  validates :refund_amount,
            numericality: { greater_than_or_equal_to: 0 }
  validate :must_have_at_least_one_item

  scope :recent, -> { order(processed_at: :desc, created_at: :desc) }

  def items_quantity
    return_items.sum(:quantity)
  end

  def refund_method_label
    I18n.t("refund_methods.#{refund_method}", default: refund_method.humanize)
  end

  def self.refund_method_options
    REFUND_METHODS.map do |method|
      [ I18n.t("refund_methods.#{method}", default: method.humanize), method ]
    end
  end

  private

  def reject_return_item?(attributes)
    attributes["quantity"].blank? || attributes["quantity"].to_d <= 0
  end

  def must_have_at_least_one_item
    return if return_items.reject(&:marked_for_destruction?).any?

    errors.add(:base, "Select at least one item to return")
  end

  def assign_return_number
    return if return_number.present?

    date_part = (processed_at || Time.current).strftime("%Y%m%d")
    prefix = "RET-#{date_part}-"

    next_id = self.class.where("return_number LIKE ?", "#{prefix}%").count + 1

    loop do
      candidate = format("%s%04d", prefix, next_id)
      break self.return_number = candidate unless self.class.exists?(return_number: candidate)

      next_id += 1
    end
  end
end
