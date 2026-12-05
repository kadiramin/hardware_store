class CreateProductUnits < ActiveRecord::Migration[8.1]
  def change
    create_table :product_units do |t|
      t.references :product, null: false, foreign_key: true
      t.references :unit, null: false, foreign_key: true

      # Number of base units represented by one selected unit.
      t.decimal :conversion_factor,
                precision: 20,
                scale: 6,
                null: false

      t.boolean :is_base_unit, default: false, null: false
      t.boolean :is_sellable, default: true, null: false
      t.boolean :is_purchasable, default: true, null: false

      # Default prices for this packaging/unit option.
      t.decimal :selling_price, precision: 19, scale: 4
      t.decimal :purchase_price, precision: 19, scale: 4

      t.timestamps
    end

    add_index :product_units,
              [ :product_id, :unit_id ],
              unique: true

    add_index :product_units,
              :product_id,
              unique: true,
              where: "is_base_unit = TRUE",
              name: "index_product_units_on_one_base_unit"

    add_check_constraint :product_units,
                         "conversion_factor > 0",
                         name: "product_units_conversion_positive"

    add_check_constraint :product_units,
                         "NOT is_base_unit OR conversion_factor = 1",
                         name: "product_units_base_conversion"

    add_check_constraint :product_units,
                         "selling_price IS NULL OR selling_price >= 0",
                         name: "product_units_selling_price_nonnegative"

    add_check_constraint :product_units,
                         "purchase_price IS NULL OR purchase_price >= 0",
                         name: "product_units_purchase_price_nonnegative"
  end
end
