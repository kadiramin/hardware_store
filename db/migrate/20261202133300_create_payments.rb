class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.references :order, null: false, foreign_key: true
      t.decimal :amount, precision: 16, scale: 2, null: false
      t.string :payment_method, default: "cash", null: false
      t.date :paid_on, null: false
      t.string :reference
      t.text :notes
      t.timestamps
    end

    add_index :payments, :paid_on

    add_check_constraint :payments,
                         "amount > 0",
                         name: "payments_positive_amount"

    add_check_constraint :payments,
                         "payment_method IN ('cash', 'bank_transfer', 'card', 'cheque')",
                         name: "payments_valid_method"
  end
end
