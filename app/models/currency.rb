class Currency < ApplicationRecord
  has_many :exchange_rates_from,
           class_name: "ExchangeRate",
           foreign_key: :from_currency_id,
           dependent: :restrict_with_error

  has_many :exchange_rates_to,
           class_name: "ExchangeRate",
           foreign_key: :to_currency_id,
           dependent: :restrict_with_error

  has_many :product_unit_prices,
           dependent: :restrict_with_error

  validates :code, presence: true, uniqueness: true
  validates :name, presence: true

  validates :decimal_places,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0,
              less_than_or_equal_to: 6
            }

  scope :active, -> { where(active: true) }

  def self.base_currency
    find_by!(is_base: true)
  end
end
