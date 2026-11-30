
# app/models/barcode.rb
class Barcode < ApplicationRecord
  belongs_to :product
  belongs_to :product_unit

  validates :code, presence: true, uniqueness: true

  validates :symbology,
            inclusion: { in: %w[CODE128 EAN13 UPC_A QR] }

  validate :product_unit_belongs_to_product

  private

  def product_unit_belongs_to_product
    return if product_unit.blank? || product_id.blank?

    unless product_unit.product_id == product_id
      errors.add(:product_unit, "must belong to the selected product")
    end
  end
end

