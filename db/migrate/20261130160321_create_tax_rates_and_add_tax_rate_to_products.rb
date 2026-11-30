class CreateTaxRatesAndAddTaxRateToProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :tax_rates do |t|
      t.string :code, null: false
      t.string :name, null: false

      # Percentage, for example 10.0000 means 10%
      t.decimal :rate, precision: 9, scale: 4,
                       null: false

      t.boolean :active, default: true, null: false
      t.date :effective_from
      t.date :effective_until

      t.timestamps
    end

    add_index :tax_rates, :code, unique: true

    add_check_constraint :tax_rates,
                         "rate >= 0 AND rate <= 100",
                         name: "tax_rates_valid_percentage"

    add_reference :products,
                  :tax_rate,
                  foreign_key: true,
                  null: true
  end
end
