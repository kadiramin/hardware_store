class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product_unit, null: false, foreign_key: true
      t.string :description
      t.decimal :quantity, precision: 16, scale: 3, null: false
      t.decimal :unit_price, precision: 16, scale: 2, null: false
      t.decimal :line_total, precision: 16, scale: 2, default: "0.0", null: false
      t.timestamps
    end

    add_check_constraint :order_items,
                         "quantity > 0",
                         name: "order_items_positive_quantity"

    add_check_constraint :order_items,
                         "unit_price >= 0 AND line_total >= 0",
                         name: "order_items_nonnegative_amounts"
  end
end
