# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_11_30_164022) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "barcodes", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.bigint "product_unit_id", null: false
    t.string "code", null: false
    t.string "symbology", default: "CODE128", null: false
    t.boolean "is_primary", default: false, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_barcodes_on_code", unique: true
    t.index ["product_id", "product_unit_id"], name: "index_barcodes_on_product_id_and_product_unit_id"
    t.index ["product_id"], name: "index_barcodes_on_one_primary_barcode", unique: true, where: "(is_primary = true)"
    t.index ["product_id"], name: "index_barcodes_on_product_id"
    t.index ["product_unit_id"], name: "index_barcodes_on_product_unit_id"
    t.check_constraint "symbology::text = ANY (ARRAY['CODE128'::character varying, 'EAN13'::character varying, 'UPC_A'::character varying, 'QR'::character varying]::text[])", name: "barcodes_symbology_valid"
  end

  create_table "categories", force: :cascade do |t|
    t.bigint "parent_id"
    t.string "code", null: false
    t.boolean "active", default: true, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_categories_on_code", unique: true
    t.index ["parent_id"], name: "index_categories_on_parent_id"
  end

  create_table "category_translations", force: :cascade do |t|
    t.bigint "category_id", null: false
    t.string "locale", null: false
    t.string "name", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id", "locale"], name: "index_category_translations_on_category_locale", unique: true
    t.index ["category_id"], name: "index_category_translations_on_category_id"
  end

  create_table "currencies", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.string "symbol"
    t.integer "decimal_places", default: 2, null: false
    t.boolean "active", default: true, null: false
    t.boolean "is_base", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_currencies_on_code", unique: true
    t.index ["is_base"], name: "index_currencies_on_one_base_currency", unique: true, where: "(is_base = true)"
    t.check_constraint "decimal_places >= 0 AND decimal_places <= 6", name: "currencies_decimal_places_valid"
  end

  create_table "exchange_rates", force: :cascade do |t|
    t.bigint "from_currency_id", null: false
    t.bigint "to_currency_id", null: false
    t.decimal "rate", precision: 24, scale: 10, null: false
    t.string "rate_type", default: "mid", null: false
    t.string "source"
    t.datetime "effective_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["from_currency_id", "to_currency_id", "rate_type", "effective_at"], name: "index_exchange_rates_on_currency_pair_and_date", unique: true
    t.index ["from_currency_id"], name: "index_exchange_rates_on_from_currency_id"
    t.index ["to_currency_id"], name: "index_exchange_rates_on_to_currency_id"
    t.check_constraint "from_currency_id <> to_currency_id", name: "exchange_rates_different_currencies"
    t.check_constraint "rate > 0::numeric", name: "exchange_rates_rate_positive"
    t.check_constraint "rate_type::text = ANY (ARRAY['buy'::character varying, 'sell'::character varying, 'mid'::character varying]::text[])", name: "exchange_rates_valid_type"
  end

  create_table "inventory_balances", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.bigint "warehouse_id", null: false
    t.decimal "quantity", precision: 20, scale: 6, default: "0.0", null: false
    t.decimal "average_cost", precision: 24, scale: 6, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id", "warehouse_id"], name: "index_inventory_balances_on_product_warehouse", unique: true
    t.index ["product_id"], name: "index_inventory_balances_on_product_id"
    t.index ["warehouse_id"], name: "index_inventory_balances_on_warehouse_id"
    t.check_constraint "average_cost >= 0::numeric", name: "inventory_balances_cost_nonnegative"
    t.check_constraint "quantity >= 0::numeric", name: "inventory_balances_nonnegative"
  end

  create_table "inventory_movements", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.bigint "product_unit_id", null: false
    t.bigint "warehouse_id", null: false
    t.bigint "currency_id"
    t.string "movement_type", null: false
    t.string "status", default: "draft", null: false
    t.decimal "quantity", precision: 20, scale: 6, null: false
    t.decimal "base_quantity", precision: 20, scale: 6, null: false
    t.decimal "unit_cost", precision: 20, scale: 6
    t.decimal "exchange_rate", precision: 24, scale: 10
    t.decimal "functional_cost", precision: 24, scale: 6
    t.string "reference_number"
    t.text "notes"
    t.datetime "occurred_at", null: false
    t.datetime "posted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["currency_id"], name: "index_inventory_movements_on_currency_id"
    t.index ["movement_type"], name: "index_inventory_movements_on_movement_type"
    t.index ["product_id", "warehouse_id", "occurred_at"], name: "index_inventory_movements_on_product_warehouse_date"
    t.index ["product_id"], name: "index_inventory_movements_on_product_id"
    t.index ["product_unit_id"], name: "index_inventory_movements_on_product_unit_id"
    t.index ["reference_number"], name: "index_inventory_movements_on_reference_number"
    t.index ["status"], name: "index_inventory_movements_on_status"
    t.index ["warehouse_id"], name: "index_inventory_movements_on_warehouse_id"
    t.check_constraint "exchange_rate IS NULL OR exchange_rate > 0::numeric", name: "inventory_movements_valid_exchange_rate"
    t.check_constraint "movement_type::text = ANY (ARRAY['opening'::character varying, 'purchase'::character varying, 'sale'::character varying, 'customer_return'::character varying, 'supplier_return'::character varying, 'adjustment_in'::character varying, 'adjustment_out'::character varying, 'transfer_in'::character varying, 'transfer_out'::character varying, 'damage'::character varying, 'loss'::character varying]::text[])", name: "inventory_movements_valid_type"
    t.check_constraint "quantity > 0::numeric AND base_quantity > 0::numeric", name: "inventory_movements_positive_quantities"
    t.check_constraint "status::text = ANY (ARRAY['draft'::character varying, 'posted'::character varying, 'reversed'::character varying]::text[])", name: "inventory_movements_valid_status"
    t.check_constraint "unit_cost IS NULL OR unit_cost >= 0::numeric", name: "inventory_movements_valid_unit_cost"
  end

  create_table "product_translations", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.string "locale", null: false
    t.string "name", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id", "locale"], name: "index_product_translations_on_product_locale", unique: true
    t.index ["product_id"], name: "index_product_translations_on_product_id"
  end

  create_table "product_unit_prices", force: :cascade do |t|
    t.bigint "product_unit_id", null: false
    t.bigint "currency_id", null: false
    t.string "price_type", null: false
    t.decimal "amount", precision: 20, scale: 6, null: false
    t.date "valid_from", null: false
    t.date "valid_until"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["currency_id"], name: "index_product_unit_prices_on_currency_id"
    t.index ["product_unit_id", "currency_id", "price_type", "valid_from"], name: "index_product_unit_prices_on_unit_currency_type_date", unique: true
    t.index ["product_unit_id"], name: "index_product_unit_prices_on_product_unit_id"
    t.check_constraint "amount >= 0::numeric", name: "product_unit_prices_amount_nonnegative"
    t.check_constraint "price_type::text = ANY (ARRAY['purchase'::character varying, 'selling'::character varying]::text[])", name: "product_unit_prices_valid_type"
    t.check_constraint "valid_until IS NULL OR valid_until >= valid_from", name: "product_unit_prices_valid_dates"
  end

  create_table "product_units", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.bigint "unit_id", null: false
    t.decimal "conversion_factor", precision: 20, scale: 6, null: false
    t.boolean "is_base_unit", default: false, null: false
    t.boolean "is_sellable", default: true, null: false
    t.boolean "is_purchasable", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id", "unit_id"], name: "index_product_units_on_product_id_and_unit_id", unique: true
    t.index ["product_id"], name: "index_product_units_on_one_base_unit", unique: true, where: "(is_base_unit = true)"
    t.index ["product_id"], name: "index_product_units_on_product_id"
    t.index ["unit_id"], name: "index_product_units_on_unit_id"
    t.check_constraint "NOT is_base_unit OR conversion_factor = 1::numeric", name: "product_units_base_conversion"
    t.check_constraint "conversion_factor > 0::numeric", name: "product_units_conversion_positive"
  end

  create_table "products", force: :cascade do |t|
    t.bigint "category_id", null: false
    t.string "sku", null: false
    t.boolean "active", default: true, null: false
    t.boolean "track_inventory", default: true, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "tax_rate_id"
    t.index ["active"], name: "index_products_on_active"
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["sku"], name: "index_products_on_sku", unique: true
    t.index ["tax_rate_id"], name: "index_products_on_tax_rate_id"
  end

  create_table "tax_rates", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.decimal "rate", precision: 9, scale: 4, null: false
    t.boolean "active", default: true, null: false
    t.date "effective_from"
    t.date "effective_until"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_tax_rates_on_code", unique: true
    t.check_constraint "rate >= 0::numeric AND rate <= 100::numeric", name: "tax_rates_valid_percentage"
  end

  create_table "unit_translations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "unit_id", null: false
    t.string "locale", null: false
    t.string "name", null: false
    t.index ["unit_id", "locale"], name: "index_unit_translations_on_unit_and_locale", unique: true
    t.index ["unit_id"], name: "index_unit_translations_on_unit_id"
    t.check_constraint "locale::text = ANY (ARRAY['en'::character varying, 'ar'::character varying]::text[])", name: "unit_translations_valid_locale"
  end

  create_table "units", force: :cascade do |t|
    t.string "code", null: false
    t.string "dimension", null: false
    t.string "symbol"
    t.integer "decimal_places", default: 3, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_units_on_code", unique: true
    t.check_constraint "decimal_places >= 0 AND decimal_places <= 6", name: "units_decimal_places_valid"
    t.check_constraint "dimension::text = ANY (ARRAY['count'::character varying, 'length'::character varying, 'mass'::character varying, 'volume'::character varying, 'area'::character varying, 'other'::character varying]::text[])", name: "units_dimension_valid"
  end

  create_table "warehouses", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.text "address"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_warehouses_on_code", unique: true
  end

  add_foreign_key "barcodes", "product_units"
  add_foreign_key "barcodes", "products"
  add_foreign_key "categories", "categories", column: "parent_id"
  add_foreign_key "category_translations", "categories"
  add_foreign_key "exchange_rates", "currencies", column: "from_currency_id"
  add_foreign_key "exchange_rates", "currencies", column: "to_currency_id"
  add_foreign_key "inventory_balances", "products"
  add_foreign_key "inventory_balances", "warehouses"
  add_foreign_key "inventory_movements", "currencies"
  add_foreign_key "inventory_movements", "product_units"
  add_foreign_key "inventory_movements", "products"
  add_foreign_key "inventory_movements", "warehouses"
  add_foreign_key "product_translations", "products"
  add_foreign_key "product_unit_prices", "currencies"
  add_foreign_key "product_unit_prices", "product_units"
  add_foreign_key "product_units", "products"
  add_foreign_key "product_units", "units"
  add_foreign_key "products", "categories"
  add_foreign_key "products", "tax_rates"
  add_foreign_key "unit_translations", "units"
end
