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

ActiveRecord::Schema[8.1].define(version: 2026_11_30_150739) do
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

  create_table "product_units", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.bigint "unit_id", null: false
    t.decimal "conversion_factor", precision: 20, scale: 6, null: false
    t.boolean "is_base_unit", default: false, null: false
    t.boolean "is_sellable", default: true, null: false
    t.boolean "is_purchasable", default: true, null: false
    t.decimal "selling_price", precision: 19, scale: 4
    t.decimal "purchase_price", precision: 19, scale: 4
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id", "unit_id"], name: "index_product_units_on_product_id_and_unit_id", unique: true
    t.index ["product_id"], name: "index_product_units_on_one_base_unit", unique: true, where: "(is_base_unit = true)"
    t.index ["product_id"], name: "index_product_units_on_product_id"
    t.index ["unit_id"], name: "index_product_units_on_unit_id"
    t.check_constraint "NOT is_base_unit OR conversion_factor = 1::numeric", name: "product_units_base_conversion"
    t.check_constraint "conversion_factor > 0::numeric", name: "product_units_conversion_positive"
    t.check_constraint "purchase_price IS NULL OR purchase_price >= 0::numeric", name: "product_units_purchase_price_nonnegative"
    t.check_constraint "selling_price IS NULL OR selling_price >= 0::numeric", name: "product_units_selling_price_nonnegative"
  end

  create_table "products", force: :cascade do |t|
    t.bigint "category_id", null: false
    t.string "sku", null: false
    t.boolean "active", default: true, null: false
    t.boolean "track_inventory", default: true, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_products_on_active"
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["sku"], name: "index_products_on_sku", unique: true
  end

  create_table "unit_translations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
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

  add_foreign_key "barcodes", "product_units"
  add_foreign_key "barcodes", "products"
  add_foreign_key "categories", "categories", column: "parent_id"
  add_foreign_key "category_translations", "categories"
  add_foreign_key "product_translations", "products"
  add_foreign_key "product_units", "products"
  add_foreign_key "product_units", "units"
  add_foreign_key "products", "categories"
end
