# frozen_string_literal: true

class CreateCustomerReturns < ActiveRecord::Migration[8.1]
  def change
    create_table :customer_returns do |t|
      t.references :order, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :return_number, null: false
      t.string :refund_method, null: false, default: "cash"
      t.decimal :refund_amount, precision: 16, scale: 2, null: false, default: 0
      t.text :reason, null: false
      t.text :notes
      t.datetime :processed_at, null: false

      t.timestamps
    end

    add_index :customer_returns, :return_number, unique: true
    add_check_constraint :customer_returns,
                         "refund_amount >= 0",
                         name: "customer_returns_refund_amount_nonnegative"
    add_check_constraint :customer_returns,
                         "refund_method IN ('cash', 'card', 'bank_transfer', 'store_credit')",
                         name: "customer_returns_valid_refund_method"

    create_table :return_items do |t|
      t.references :customer_return, null: false, foreign_key: true
      t.references :order_item, null: false, foreign_key: true
      t.decimal :quantity, precision: 16, scale: 3, null: false
      t.decimal :unit_price, precision: 16, scale: 2, null: false
      t.decimal :line_total, precision: 16, scale: 2, null: false, default: 0
      t.boolean :restock, null: false, default: true

      t.timestamps
    end

    add_check_constraint :return_items,
                         "quantity > 0",
                         name: "return_items_positive_quantity"
    add_check_constraint :return_items,
                         "unit_price >= 0 AND line_total >= 0",
                         name: "return_items_nonnegative_amounts"
  end
end
