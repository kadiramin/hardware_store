# frozen_string_literal: true

# Imports customers, employees and products from Excel (.xlsx, .xls) or CSV files.
#
# Expected column headers (case-insensitive, flexible matching):
#
#   Customers:
#     first_name, last_name, email, phone, address, city, postcode,
#     company, customer_type, credit_limit, opening_balance, active,
#     id_type, id_number, date_of_birth, occupation, notes
#
#   Employees:
#     first_name, last_name, email, phone, role, department, start_date
#
#   Products:
#     sku, category, name_en, name_ar, description_en, description_ar,
#     active, track_inventory, unit, conversion_factor, is_sellable,
#     is_purchasable, selling_price, purchase_price, currency, barcode
#
# Category can be specified by code (e.g. TOOLS, PLUMBING) or name.
# Unit can be specified by code (e.g. PC, BOX, KG). Defaults to PC.
# Currency defaults to the base currency (IQD). Role mapping for employees:
# any value containing "admin" → admin, "manager" → manager, anything else → cashier.
class ImportService
  DEFAULT_FILE_DIR = Rails.root.join("..", "..", "Documents", "hardware_store").freeze

  IMPORT_TYPES = %i[customers employees products].freeze

  class Error < StandardError; end

  attr_reader :file_path, :import_type, :results

  def initialize(file_path:, import_type:)
    @file_path = file_path
    @import_type = import_type.to_sym
    @results = { created: 0, skipped: 0, errors: [] }
    @category_cache = {}
    @unit_cache = {}
    @currency_cache = {}

    validate_type!
    validate_file!
  end

  def call
    ext = File.extname(file_path).downcase.delete(".")
    ext = :csv unless %w[csv xlsx xls].include?(ext)

    spreadsheet = Roo::Spreadsheet.open(file_path, extension: ext)
    sheet = spreadsheet.sheet(0)

    raw_headers = sheet.row(1)
    headers = normalize_headers(raw_headers)

    # Start from row 2 to skip the header row.
    (2..sheet.last_row).each do |row_index|
      row_values = sheet.row(row_index)
      next if row_values.compact_blank.empty?

      row = headers.zip(row_values).to_h
      # Preserve raw values as a fallback for columns that may be misaligned
      # in the source file (e.g. trailing SKU after empty intermediate fields).
      row[:__raw__] = row_values.compact_blank

      begin
        import_row(row)
      rescue => e
        results[:errors] << "Row #{row_index}: #{e.message}"
      end
    end

    results
  end

  private

  def validate_type!
    return if IMPORT_TYPES.include?(import_type)

    raise Error, "Invalid import type: #{import_type}. Expected one of: #{IMPORT_TYPES.join(", ")}"
  end

  def validate_file!
    return if File.exist?(file_path)

    raise Error, "File not found: #{file_path}"
  end

  def normalize_headers(row)
    row.map do |h|
      next if h.nil? || h.to_s.strip.empty?

      h.to_s.strip.downcase.gsub(/[^a-z0-9_]/, "_").gsub(/_+/, "_").gsub(/^_|_$/, "").to_sym
    end.compact
  end

  def import_row(row)
    case import_type
    when :customers then import_customer(row)
    when :employees then import_employee(row)
    when :products then import_product(row)
    end
  end

  # ------------------------------------------------------------------
  # Customers
  # ------------------------------------------------------------------

  def import_customer(row)
    full_name = build_full_name(row[:first_name], row[:last_name])

    customer = Customer.new(
      full_name: full_name.presence || row[:name].to_s.strip,
      phone: row[:phone].to_s.strip,
      email: row[:email].to_s.strip.presence,
      address: row[:address].to_s.strip.presence,
      city: row[:city].to_s.strip.presence,
      postal_code: row[:postcode].to_s.strip.presence,
      occupation: row[:company].to_s.strip.presence,
      notes: build_customer_notes(row),
      active: truthy?(row[:active]),
      credit_limit: parse_decimal(row[:credit_limit]),
      opening_balance: parse_decimal(row[:opening_balance])
    )

    if customer.save
      results[:created] += 1
    else
      results[:skipped] += 1
      results[:errors] << "Customer #{full_name}: #{customer.errors.full_messages.join(", ")}"
    end
  end

  # ------------------------------------------------------------------
  # Employees
  # ------------------------------------------------------------------

  def import_employee(row)
    full_name = build_full_name(row[:first_name], row[:last_name])

    user = User.new(
      full_name: full_name.presence || row[:name].to_s.strip,
      email: row[:email].to_s.strip.downcase,
      phone: row[:phone].to_s.strip.presence,
      role: map_role(row[:role]),
      active: true
    )

    temp_password = Devise.friendly_token.first(12)
    user.password = temp_password
    user.password_confirmation = temp_password

    if user.save
      results[:created] += 1
    else
      results[:skipped] += 1
      results[:errors] << "Employee #{full_name}: #{user.errors.full_messages.join(", ")}"
    end
  end

  # ------------------------------------------------------------------
  # Products
  # ------------------------------------------------------------------

  def import_product(row)
    raw = row[:__raw__] || []
    sku = extract_sku(row, raw)
    raise Error, "SKU is required" if sku.blank?

    if Product.exists?(sku:)
      results[:skipped] += 1
      results[:errors] << "Product SKU #{sku}: already exists"
      return
    end

    category = find_category(row[:category])
    category ||= Category.find_by(code: "PLUMBING") || Category.first
    raise Error, "No category available" if category.blank?

    unit = find_unit(row[:unit] || "PC")
    raise Error, "Unit not found: #{row[:unit]}" if unit.blank?

    currency = find_currency(row[:currency] || "IQD")

    ActiveRecord::Base.transaction do
      product = Product.new(
        sku: sku,
        category: category,
        active: truthy?(row[:active]),
        track_inventory: truthy?(row[:track_inventory]),
        notes: build_product_notes(row)
      )

      # English translation (required)
      product.product_translations.build(
        locale: "en",
        name: row[:name_en].to_s.strip.presence || row[:name].to_s.strip,
        description: row[:description_en].to_s.strip.presence
      )

      # Arabic translation (optional)
      name_ar = row[:name_ar].to_s.strip.presence
      desc_ar = row[:description_ar].to_s.strip.presence
      if name_ar.present? || desc_ar.present?
        product.product_translations.build(
          locale: "ar",
          name: name_ar || row[:name_en].to_s.strip.presence || row[:name].to_s.strip,
          description: desc_ar
        )
      end

      # Base product unit
      conversion = parse_decimal(row[:conversion_factor])
      conversion = 1 if conversion.zero?

      product.product_units.build(
        unit: unit,
        conversion_factor: conversion,
        is_base_unit: true,
        is_sellable: truthy?(row[:is_sellable]),
        is_purchasable: truthy?(row[:is_purchasable])
      )

      # Pricing
      selling_price = parse_decimal(row[:selling_price] || row[:price_gbp])
      purchase_price = parse_decimal(row[:purchase_price])

      if selling_price.positive? && currency
        product.product_units.first.product_unit_prices.build(
          currency: currency,
          price_type: "selling",
          amount: selling_price,
          valid_from: Date.current
        )
      end

      if purchase_price.positive? && currency
        product.product_units.first.product_unit_prices.build(
          currency: currency,
          price_type: "purchase",
          amount: purchase_price,
          valid_from: Date.current
        )
      end

      # Barcode
      barcode_value = row[:barcode].to_s.strip.presence
      if barcode_value.present?
        product.barcodes.build(
          code: barcode_value,
          symbology: "CODE128",
          is_primary: true
        )
      end

      if product.save
        results[:created] += 1
      else
        results[:skipped] += 1
        results[:errors] << "Product #{sku}: #{product.errors.full_messages.join(", ")}"
        raise ActiveRecord::Rollback
      end
    end
  end

  # ------------------------------------------------------------------
  # Helpers
  # ------------------------------------------------------------------

  def build_full_name(first_name, last_name)
    [first_name, last_name].compact_blank.map(&:strip).reject(&:empty?).join(" ")
  end

  def build_customer_notes(row)
    parts = []
    parts << "Type: #{row[:customer_type]}" if row[:customer_type].present?
    parts << "Department: #{row[:department]}" if row[:department].present?
    parts << row[:notes].to_s.strip if row[:notes].present?
    parts.compact_blank.join(" · ")
  end

  def build_product_notes(row)
    parts = []
    parts << "Brand: #{row[:brand]}" if row[:brand].present?
    parts << row[:notes].to_s.strip if row[:notes].present?
    parts.compact_blank.join(" · ")
  end

  # Extracts a SKU from the mapped row, falling back to the last raw column
  # when the source file has misaligned trailing fields.
  def extract_sku(row, raw)
    sku = row[:sku].to_s.strip
    return sku if sku.present? && !looks_like_non_sku?(sku)

    raw_last = raw.last.to_s.strip
    return raw_last if raw_last.present? && !looks_like_non_sku?(raw_last)

    sku
  end

  def looks_like_non_sku?(value)
    v = value.to_s.strip.downcase
    v == "true" || v == "false" || v.match?(/\A\d+(\.\d+)?\z/)
  end

  def find_category(value)
    return nil if value.blank?

    key = value.to_s.strip
    return @category_cache[key] if @category_cache.key?(key)

    # Try by code first, then by English name
    category = Category.find_by(code: key.upcase)
    category ||= Category.joins(:category_translations)
                         .where(category_translations: { locale: "en", name: key })
                         .first

    # Auto-create missing categories so the import is self-contained.
    unless category
      code = key.parameterize.upcase
      code = "CAT-#{code}" if code.length < 3
      category = Category.create!(
        code: code,
        active: true,
        position: Category.maximum(:position).to_i + 1
      )
      category.category_translations.create!(
        locale: "en",
        name: key
      )
      category.category_translations.create!(
        locale: "ar",
        name: key
      )
    end

    @category_cache[key] = category
  end

  def find_unit(value)
    return nil if value.blank?

    key = value.to_s.strip.upcase
    return @unit_cache[key] if @unit_cache.key?(key)

    unit = Unit.find_by(code: key)
    @unit_cache[key] = unit
  end

  def find_currency(value)
    return nil if value.blank?

    key = value.to_s.strip.upcase
    return @currency_cache[key] if @currency_cache.key?(key)

    currency = Currency.find_by(code: key)
    @currency_cache[key] = currency
  end

  def map_role(value)
    role = value.to_s.strip.downcase
    return "admin" if role.include?("admin")
    return "manager" if role.include?("manag")
    "cashier"
  end

  def truthy?(value)
    return true if value.nil?

    ["true", "1", "yes", "y", "active"].include?(value.to_s.strip.downcase)
  end

  def parse_decimal(value)
    return 0 if value.nil? || value.to_s.strip.empty?

    value.to_s.strip.gsub(/[^\d\.]/, "").to_d
  rescue
    0
  end
end
