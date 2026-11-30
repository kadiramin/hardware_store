class InventoryBalance < ApplicationRecord
  belongs_to :product
  belongs_to :warehouse

  validates :product_id,
            uniqueness: { scope: :warehouse_id }

  validates :quantity,
            numericality: { greater_than_or_equal_to: 0 }

  validates :average_cost,
            numericality: { greater_than_or_equal_to: 0 }
end
