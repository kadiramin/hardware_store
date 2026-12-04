class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.string :order_number, null: false
      t.string :reference_number
      t.references :customer, null: false, foreign_key: true
      t.references :currency, null: false, foreign_key: true
      t.date :order_date, null: false
      t.date :due_date
      t.string :status, default: "confirmed", null: false
      t.string :payment_type, default: "full", null: false
      t.string :payment_status, default: "unpaid", null: false
      t.decimal :subtotal, precision: 16, scale: 2, default: "0.0", null: false
      t.decimal :discount_amount, precision: 16, scale: 2, default: "0.0", null: false
      t.decimal :tax_amount, precision: 16, scale: 2, default: "0.0", null: false
      t.decimal :total, precision: 16, scale: 2, default: "0.0", null: false
      t.decimal :amount_paid, precision: 16, scale: 2, default: "0.0", null: false
      t.decimal :balance_due, precision: 16, scale: 2, default: "0.0", null: false
      t.datetime :fulfilled_at
      t.text :notes
      t.timestamps
    end

    add_index :orders, :order_number, unique: true
    add_index :orders, :reference_number
    add_index :orders, :status
    add_index :orders, :payment_type
    add_index :orders, :payment_status
    add_index :orders, :order_date

    add_check_constraint :orders,
                         "payment_type IN ('full', 'credit')",
                         name: "orders_valid_payment_type"

    add_check_constraint :orders,
                         "status IN ('draft', 'confirmed', 'fulfilled', 'cancelled')",
                         name: "orders_valid_status"

    add_check_constraint :orders,
                         "payment_status IN ('unpaid', 'partial', 'paid')",
                         name: "orders_valid_payment_status"

    add_check_constraint :orders,
                         "subtotal >= 0 AND discount_amount >= 0 AND tax_amount >= 0 AND total >= 0",
                         name: "orders_nonnegative_amounts"

    add_check_constraint :orders,
                         "amount_paid >= 0 AND balance_due >= 0",
                         name: "orders_nonnegative_payments"
  end
end
