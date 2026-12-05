class ReturnItem < ApplicationRecord
  belongs_to :customer_return
  belongs_to :order_item

  before_validation :copy_order_item_price
  before_validation :calculate_line_total

  validates :quantity,
            numericality: { greater_than: 0 }
  validates :unit_price,
            numericality: { greater_than_or_equal_to: 0 }
  validates :line_total,
            numericality: { greater_than_or_equal_to: 0 }

  validate :quantity_cannot_exceed_returnable

  delegate :product, :product_unit, :unit, to: :order_item
  delegate :order, to: :order_item

  def product_name
    order_item.product_name
  end

  def unit_name
    order_item.unit_name
  end

  def base_quantity
    quantity.to_d * order_item.product_unit.conversion_factor.to_d
  end

  private

  def copy_order_item_price
    self.unit_price = order_item.unit_price if unit_price.blank? && order_item.present?
  end

  def calculate_line_total
    self.line_total = (quantity.to_d * unit_price.to_d).round(2)
  end

  def quantity_cannot_exceed_returnable
    return if order_item.blank? || quantity.blank?
    return if quantity.to_d <= order_item.returnable_quantity

    errors.add(:quantity, "cannot be more than the #{order_item.returnable_quantity.to_f} still returnable")
  end
end
