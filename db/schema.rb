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

ActiveRecord::Schema[8.1].define(version: 2026_12_06_111632) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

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
    t.check_constraint "symbology::text = ANY (ARRAY['CODE128'::character varying::text, 'EAN13'::character varying::text, 'UPC_A'::character varying::text, 'QR'::character varying::text])", name: "barcodes_symbology_valid"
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

  create_table "customer_returns", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.bigint "user_id", null: false
    t.string "return_number", null: false
    t.string "refund_method", default: "cash", null: false
    t.decimal "refund_amount", precision: 16, scale: 2, default: "0.0", null: false
    t.text "reason", null: false
    t.text "notes"
    t.datetime "processed_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_customer_returns_on_order_id"
    t.index ["return_number"], name: "index_customer_returns_on_return_number", unique: true
    t.index ["user_id"], name: "index_customer_returns_on_user_id"
    t.check_constraint "refund_amount >= 0::numeric", name: "customer_returns_refund_amount_nonnegative"
    t.check_constraint "refund_method::text = ANY (ARRAY['cash'::character varying::text, 'card'::character varying::text, 'bank_transfer'::character varying::text, 'store_credit'::character varying::text])", name: "customer_returns_valid_refund_method"
  end

  create_table "customers", force: :cascade do |t|
    t.string "customer_number", null: false
    t.string "full_name", null: false
    t.string "full_name_ar"
    t.string "phone"
    t.string "phone_alt"
    t.string "email"
    t.string "id_type", default: "national_id", null: false
    t.string "id_number"
    t.date "date_of_birth"
    t.text "address"
    t.string "city"
    t.string "district"
    t.string "governorate"
    t.string "postal_code"
    t.string "occupation"
    t.text "notes"
    t.boolean "active", default: true, null: false
    t.decimal "credit_limit", precision: 16, scale: 2, default: "0.0", null: false
    t.decimal "opening_balance", precision: 16, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_customers_on_active"
    t.index ["customer_number"], name: "index_customers_on_customer_number", unique: true
    t.index ["full_name"], name: "index_customers_on_full_name"
    t.index ["id_number"], name: "index_customers_on_id_number"
    t.index ["phone"], name: "index_customers_on_phone"
    t.check_constraint "credit_limit >= 0::numeric", name: "customers_credit_limit_nonnegative"
    t.check_constraint "opening_balance >= 0::numeric", name: "customers_opening_balance_nonnegative"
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
    t.check_constraint "rate_type::text = ANY (ARRAY['buy'::character varying::text, 'sell'::character varying::text, 'mid'::character varying::text])", name: "exchange_rates_valid_type"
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
    t.check_constraint "movement_type::text = ANY (ARRAY['opening'::character varying::text, 'purchase'::character varying::text, 'sale'::character varying::text, 'customer_return'::character varying::text, 'supplier_return'::character varying::text, 'adjustment_in'::character varying::text, 'adjustment_out'::character varying::text, 'transfer_in'::character varying::text, 'transfer_out'::character varying::text, 'damage'::character varying::text, 'loss'::character varying::text])", name: "inventory_movements_valid_type"
    t.check_constraint "quantity > 0::numeric AND base_quantity > 0::numeric", name: "inventory_movements_positive_quantities"
    t.check_constraint "status::text = ANY (ARRAY['draft'::character varying::text, 'posted'::character varying::text, 'reversed'::character varying::text])", name: "inventory_movements_valid_status"
    t.check_constraint "unit_cost IS NULL OR unit_cost >= 0::numeric", name: "inventory_movements_valid_unit_cost"
  end

  create_table "order_items", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.bigint "product_unit_id", null: false
    t.string "description"
    t.decimal "quantity", precision: 16, null: false
    t.decimal "unit_price", precision: 16, scale: 2, null: false
    t.decimal "line_total", precision: 16, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_unit_id"], name: "index_order_items_on_product_unit_id"
    t.check_constraint "quantity > 0::numeric", name: "order_items_positive_quantity"
    t.check_constraint "unit_price >= 0::numeric AND line_total >= 0::numeric", name: "order_items_nonnegative_amounts"
  end

  create_table "orders", force: :cascade do |t|
    t.string "order_number", null: false
    t.string "reference_number"
    t.bigint "customer_id"
    t.bigint "currency_id", null: false
    t.date "order_date", null: false
    t.date "due_date"
    t.string "status", default: "confirmed", null: false
    t.string "payment_type", default: "full", null: false
    t.string "payment_status", default: "unpaid", null: false
    t.decimal "subtotal", precision: 16, scale: 2, default: "0.0", null: false
    t.decimal "discount_amount", precision: 16, scale: 2, default: "0.0", null: false
    t.decimal "tax_amount", precision: 16, scale: 2, default: "0.0", null: false
    t.decimal "total", precision: 16, scale: 2, default: "0.0", null: false
    t.decimal "amount_paid", precision: 16, scale: 2, default: "0.0", null: false
    t.decimal "balance_due", precision: 16, scale: 2, default: "0.0", null: false
    t.datetime "fulfilled_at"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.decimal "refunded_amount", precision: 16, scale: 2, default: "0.0", null: false
    t.index ["currency_id"], name: "index_orders_on_currency_id"
    t.index ["customer_id"], name: "index_orders_on_customer_id"
    t.index ["order_date"], name: "index_orders_on_order_date"
    t.index ["order_number"], name: "index_orders_on_order_number", unique: true
    t.index ["payment_status"], name: "index_orders_on_payment_status"
    t.index ["payment_type"], name: "index_orders_on_payment_type"
    t.index ["reference_number"], name: "index_orders_on_reference_number"
    t.index ["status"], name: "index_orders_on_status"
    t.index ["user_id"], name: "index_orders_on_user_id"
    t.check_constraint "amount_paid >= 0::numeric AND balance_due >= 0::numeric", name: "orders_nonnegative_payments"
    t.check_constraint "payment_status::text = ANY (ARRAY['unpaid'::character varying::text, 'partial'::character varying::text, 'paid'::character varying::text])", name: "orders_valid_payment_status"
    t.check_constraint "payment_type::text = ANY (ARRAY['full'::character varying::text, 'credit'::character varying::text])", name: "orders_valid_payment_type"
    t.check_constraint "refunded_amount >= 0::numeric", name: "orders_refunded_amount_nonnegative"
    t.check_constraint "status::text = ANY (ARRAY['draft'::character varying::text, 'confirmed'::character varying::text, 'fulfilled'::character varying::text, 'cancelled'::character varying::text])", name: "orders_valid_status"
    t.check_constraint "subtotal >= 0::numeric AND discount_amount >= 0::numeric AND tax_amount >= 0::numeric AND total >= 0::numeric", name: "orders_nonnegative_amounts"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.decimal "amount", precision: 16, scale: 2, null: false
    t.string "payment_method", default: "cash", null: false
    t.date "paid_on", null: false
    t.string "reference"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_payments_on_order_id"
    t.index ["paid_on"], name: "index_payments_on_paid_on"
    t.check_constraint "amount > 0::numeric", name: "payments_positive_amount"
    t.check_constraint "payment_method::text = ANY (ARRAY['cash'::character varying::text, 'bank_transfer'::character varying::text, 'card'::character varying::text, 'cheque'::character varying::text])", name: "payments_valid_method"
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
    t.check_constraint "price_type::text = ANY (ARRAY['purchase'::character varying::text, 'selling'::character varying::text])", name: "product_unit_prices_valid_type"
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

  create_table "return_items", force: :cascade do |t|
    t.bigint "customer_return_id", null: false
    t.bigint "order_item_id", null: false
    t.decimal "quantity", precision: 16, scale: 3, null: false
    t.decimal "unit_price", precision: 16, scale: 2, null: false
    t.decimal "line_total", precision: 16, scale: 2, default: "0.0", null: false
    t.boolean "restock", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_return_id"], name: "index_return_items_on_customer_return_id"
    t.index ["order_item_id"], name: "index_return_items_on_order_item_id"
    t.check_constraint "quantity > 0::numeric", name: "return_items_positive_quantity"
    t.check_constraint "unit_price >= 0::numeric AND line_total >= 0::numeric", name: "return_items_nonnegative_amounts"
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
    t.check_constraint "locale::text = ANY (ARRAY['en'::character varying::text, 'ar'::character varying::text])", name: "unit_translations_valid_locale"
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
    t.check_constraint "dimension::text = ANY (ARRAY['count'::character varying::text, 'length'::character varying::text, 'mass'::character varying::text, 'volume'::character varying::text, 'area'::character varying::text, 'other'::character varying::text])", name: "units_dimension_valid"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "full_name", null: false
    t.string "role", default: "cashier", null: false
    t.boolean "active", default: true, null: false
    t.string "phone"
    t.string "employee_number"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["employee_number"], name: "index_users_on_employee_number", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
    t.check_constraint "role::text = ANY (ARRAY['admin'::character varying::text, 'manager'::character varying::text, 'cashier'::character varying::text])", name: "users_valid_role"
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

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "barcodes", "product_units"
  add_foreign_key "barcodes", "products"
  add_foreign_key "categories", "categories", column: "parent_id"
  add_foreign_key "category_translations", "categories"
  add_foreign_key "customer_returns", "orders"
  add_foreign_key "customer_returns", "users"
  add_foreign_key "exchange_rates", "currencies", column: "from_currency_id"
  add_foreign_key "exchange_rates", "currencies", column: "to_currency_id"
  add_foreign_key "inventory_balances", "products"
  add_foreign_key "inventory_balances", "warehouses"
  add_foreign_key "inventory_movements", "currencies"
  add_foreign_key "inventory_movements", "product_units"
  add_foreign_key "inventory_movements", "products"
  add_foreign_key "inventory_movements", "warehouses"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "product_units"
  add_foreign_key "orders", "currencies"
  add_foreign_key "orders", "customers"
  add_foreign_key "orders", "users"
  add_foreign_key "payments", "orders"
  add_foreign_key "product_translations", "products"
  add_foreign_key "product_unit_prices", "currencies"
  add_foreign_key "product_unit_prices", "product_units"
  add_foreign_key "product_units", "products"
  add_foreign_key "product_units", "units"
  add_foreign_key "products", "categories"
  add_foreign_key "products", "tax_rates"
  add_foreign_key "return_items", "customer_returns"
  add_foreign_key "return_items", "order_items"
  add_foreign_key "unit_translations", "units"
end
