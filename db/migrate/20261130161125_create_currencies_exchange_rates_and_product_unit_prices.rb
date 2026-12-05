class CreateCurrenciesExchangeRatesAndProductUnitPrices < ActiveRecord::Migration[8.1]
  def change
    # Supported currencies
    create_table :currencies do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.string :symbol
      t.integer :decimal_places, default: 2, null: false
      t.boolean :active, default: true, null: false
      t.boolean :is_base, default: false, null: false

      t.timestamps
    end

    add_index :currencies, :code, unique: true

    add_index :currencies,
              :is_base,
              unique: true,
              where: "is_base = TRUE",
              name: "index_currencies_on_one_base_currency"

    add_check_constraint :currencies,
                         "decimal_places BETWEEN 0 AND 6",
                         name: "currencies_decimal_places_valid"

    # Historical exchange rates
    create_table :exchange_rates do |t|
      t.references :from_currency,
                   null: false,
                   foreign_key: { to_table: :currencies }

      t.references :to_currency,
                   null: false,
                   foreign_key: { to_table: :currencies }

      t.decimal :rate,
                precision: 24,
                scale: 10,
                null: false

      t.string :rate_type, default: "mid", null: false
      t.string :source

      t.datetime :effective_at, null: false

      t.timestamps
    end

    add_index :exchange_rates,
              [ :from_currency_id, :to_currency_id,
               :rate_type, :effective_at ],
              unique: true,
              name: "index_exchange_rates_on_currency_pair_and_date"

    add_check_constraint :exchange_rates,
                         "rate > 0",
                         name: "exchange_rates_rate_positive"

    add_check_constraint :exchange_rates,
                         "from_currency_id <> to_currency_id",
                         name: "exchange_rates_different_currencies"

    add_check_constraint :exchange_rates,
                         "rate_type IN ('buy', 'sell', 'mid')",
                         name: "exchange_rates_valid_type"

    # Prices for each product packaging and currency
    create_table :product_unit_prices do |t|
      t.references :product_unit,
                   null: false,
                   foreign_key: true

      t.references :currency,
                   null: false,
                   foreign_key: true

      t.string :price_type, null: false

      t.decimal :amount,
                precision: 20,
                scale: 6,
                null: false

      t.date :valid_from, null: false
      t.date :valid_until

      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :product_unit_prices,
              [ :product_unit_id, :currency_id,
               :price_type, :valid_from ],
              unique: true,
              name: "index_product_unit_prices_on_unit_currency_type_date"

    add_check_constraint :product_unit_prices,
                         "amount >= 0",
                         name: "product_unit_prices_amount_nonnegative"

    add_check_constraint :product_unit_prices,
                         "price_type IN ('purchase', 'selling')",
                         name: "product_unit_prices_valid_type"

    add_check_constraint :product_unit_prices,
                         "valid_until IS NULL OR valid_until >= valid_from",
                         name: "product_unit_prices_valid_dates"

    # Prices now live in product_unit_prices.
    remove_column :product_units, :selling_price, :decimal,
                  precision: 19, scale: 4

    remove_column :product_units, :purchase_price, :decimal,
                  precision: 19, scale: 4
  end
end
