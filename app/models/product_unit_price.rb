
class ProductUnitPrice < ApplicationRecord
  belongs_to :product_unit
  belongs_to :currency

  validates :price_type,
            inclusion: { in: %w[purchase selling] }

  validates :amount,
            numericality: { greater_than_or_equal_to: 0 }

  validates :valid_from, presence: true

  validates :currency_id,
            uniqueness: {
              scope: [:product_unit_id, :price_type, :valid_from]
            }

  validate :valid_until_after_valid_from

  private

  def valid_until_after_valid_from
    return if valid_until.blank? || valid_from.blank?

    if valid_until < valid_from
      errors.add(:valid_until, "must be after the start date")
    end
  end
end
























