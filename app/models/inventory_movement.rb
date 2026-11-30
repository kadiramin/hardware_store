class InventoryMovement < ApplicationRecord
  belongs_to :product
  belongs_to :product_unit
  belongs_to :warehouse
  belongs_to :currency, optional: true

  MOVEMENT_TYPES = %w[
    opening
    purchase
    sale
    customer_return
    supplier_return
    adjustment_in
    adjustment_out
    transfer_in
    transfer_out
    damage
    loss
  ].freeze

  validates :movement_type,
            inclusion: { in: MOVEMENT_TYPES }

  validates :status,
            inclusion: { in: %w[draft posted reversed] }

  validates :quantity,
            numericality: { greater_than: 0 }

  validates :base_quantity,
            numericality: { greater_than: 0 }

  validate :product_unit_matches_product

  scope :posted, -> { where(status: "posted") }

  private

  def product_unit_matches_product
    return if product_unit.blank? || product_id.blank?

    unless product_unit.product_id == product_id
      errors.add(:product_unit, "does not belong to this product")
    end
  end
end
