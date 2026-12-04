class CreateCustomers < ActiveRecord::Migration[8.1]
  def change
    create_table :customers do |t|
      t.string :customer_number, null: false
      t.string :full_name, null: false
      t.string :full_name_ar
      t.string :phone
      t.string :phone_alt
      t.string :email
      t.string :id_type, default: "national_id", null: false
      t.string :id_number
      t.date :date_of_birth
      t.text :address
      t.string :city
      t.string :district
      t.string :governorate
      t.string :postal_code
      t.string :occupation
      t.text :notes
      t.boolean :active, default: true, null: false
      t.decimal :credit_limit, precision: 16, scale: 2, default: "0.0", null: false
      t.decimal :opening_balance, precision: 16, scale: 2, default: "0.0", null: false
      t.timestamps
    end

    add_index :customers, :customer_number, unique: true
    add_index :customers, :phone
    add_index :customers, :id_number
    add_index :customers, :full_name
    add_index :customers, :active

    add_check_constraint :customers,
                         "credit_limit >= 0",
                         name: "customers_credit_limit_nonnegative"

    add_check_constraint :customers,
                         "opening_balance >= 0",
                         name: "customers_opening_balance_nonnegative"
  end
end
