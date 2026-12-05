class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product_unit
  has_many :return_items, dependent: :restrict_with_error

  before_validation :calculate_line_total

  validates :quantity,
            numericality: { greater_than: 0 }
  validates :unit_price,
            numericality: { greater_than_or_equal_to: 0 }
  validates :line_total,
            numericality: { greater_than_or_equal_to: 0 }

  validate :product_unit_must_be_sellable

  delegate :product, to: :product_unit
  delegate :unit, to: :product_unit

  def product_name
    product.name_for
  end

  def unit_name
    unit.name_for
  end

  def label
    "#{product_name} — #{unit_name}"
  end

  def base_quantity
    quantity.to_d * product_unit.conversion_factor.to_d
  end

  def returned_quantity
    return_items.sum(:quantity)
  end

  def returnable_quantity
    [ quantity.to_d - returned_quantity, 0 ].max
  end

  def returnable?
    returnable_quantity.positive?
  end

  private

  def calculate_line_total
    self.line_total = (quantity.to_d * unit_price.to_d).round(2)
  end

  def product_unit_must_be_sellable
    return if product_unit.blank?
    return if product_unit.is_sellable?

    errors.add(:product_unit, "is not available for sale")
  end
end
