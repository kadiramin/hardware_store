class Payment < ApplicationRecord
  PAYMENT_METHODS = %w[cash bank_transfer card cheque].freeze

  belongs_to :order

  before_validation :default_paid_on

  validates :amount,
            numericality: { greater_than: 0 }
  validates :paid_on, presence: true
  validates :payment_method, inclusion: { in: PAYMENT_METHODS }

  validate :amount_cannot_exceed_balance

  after_create :sync_order_balance!
  after_destroy :sync_order_balance!

  scope :recent, -> { order(paid_on: :desc, created_at: :desc) }

  def method_label
    I18n.t("payment_methods.#{payment_method}", default: payment_method.humanize)
  end

  private

  def default_paid_on
    self.paid_on ||= Date.current
  end

  def amount_cannot_exceed_balance
    return if order.blank? || order.new_record? || amount.blank?

    # Allow the payment to be created when the order still has an outstanding balance.
    return if amount.to_d <= order.balance_due.to_d

    errors.add(:amount, "cannot be greater than the remaining balance")
  end

  def sync_order_balance!
    return if order.blank? || order.destroyed?

    order.recalculate_payments!
  end
end
