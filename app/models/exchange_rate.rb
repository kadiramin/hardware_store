class ExchangeRate < ApplicationRecord
  belongs_to :from_currency,
             class_name: "Currency"

  belongs_to :to_currency,
             class_name: "Currency"

  validates :rate,
            numericality: { greater_than: 0 }

  validates :rate_type,
            inclusion: { in: %w[buy sell mid] }

  validates :effective_at, presence: true

  validate :currencies_must_be_different

  private

  def currencies_must_be_different
    return unless from_currency_id && to_currency_id

    if from_currency_id == to_currency_id
      errors.add(:to_currency, "must differ from source currency")
    end
  end
end
