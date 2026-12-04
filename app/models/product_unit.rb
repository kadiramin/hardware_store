
# app/models/product_unit.rb
class ProductUnit < ApplicationRecord

  belongs_to :product
  belongs_to :unit
  has_many :product_unit_prices,
         dependent: :restrict_with_error
  has_many :inventory_movements,
         dependent: :restrict_with_error


  has_many :barcodes, dependent: :restrict_with_error

  has_many :order_items, dependent: :restrict_with_error

  scope :sellable, -> { where(is_sellable: true) }

  validates :conversion_factor,
            numericality: { greater_than: 0 }

  validates :unit_id, uniqueness: { scope: :product_id }

  validate :base_unit_factor_must_be_one

  private

  def base_unit_factor_must_be_one
    return unless is_base_unit?

    errors.add(:conversion_factor, "must equal 1") unless conversion_factor == 1
  end
end

