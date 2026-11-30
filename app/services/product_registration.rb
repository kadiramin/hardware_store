class ProductRegistration
  def initialize(attributes)
    @attributes = attributes.to_h.deep_symbolize_keys
  end

  def call
    Product.transaction do
      create_product!
      create_translations!
      create_product_units!
    end

    @product
  end

  private

  def create_product!
    category = Category.find_by!(
      code: @attributes.fetch(:category_code),
      active: true
    )

    tax_rate = find_tax_rate

    @product = Product.create!(
      category: category,
      tax_rate: tax_rate,
      sku: SkuGenerator.generate,
      active: true,
      track_inventory: normalize_boolean(
        @attributes.fetch(:track_inventory, true)
      ),
      notes: @attributes[:notes]
    )
  end

  def find_tax_rate
    code = @attributes[:tax_rate_code]
    return nil if code.blank?

    TaxRate.find_by!(code: code, active: true)
  end
def create_translations!
  translations = @attributes.fetch(:translations)

  %i[en ar].each do |locale|
    data = translations.fetch(locale)

    @product.product_translations.create!(
      locale: locale.to_s,
      name: data.fetch(:name),
      description: data[:description]
    )
  end
end



def create_product_units!
  units = normalize_units(@attributes.fetch(:units))

  raise ArgumentError, "At least one product unit is required" if units.empty?

  unit_codes = units.map { |unit| unit[:unit_code].to_s }

  if unit_codes.uniq.size != unit_codes.size
    raise ArgumentError, "A product cannot have the same unit more than once"
  end

  base_units = units.select { |unit| unit[:is_base_unit] }

  unless base_units.size == 1
    raise ArgumentError, "Exactly one base unit is required"
  end

  units.each do |unit_data|
    create_product_unit!(unit_data)
  end
end




















  def normalize_units(raw_units)
    collection =
      if raw_units.is_a?(Hash)
        raw_units.values
      else
        Array(raw_units)
      end

    collection.reject(&:blank?).map do |unit|
      data = unit.to_h.symbolize_keys

      data[:is_base_unit] =
        normalize_boolean(data[:is_base_unit])

      data[:is_sellable] =
        normalize_boolean(data.fetch(:is_sellable, true))

      data[:is_purchasable] =
        normalize_boolean(data.fetch(:is_purchasable, true))

      data
    end
  end

  def normalize_boolean(value)
    [true, 1, "1", "true", "on"].include?(value)
  end

  def create_product_unit!(data)
    unit = Unit.find_by!(
      code: data.fetch(:unit_code),
      active: true
    )

    product_unit = @product.product_units.create!(
      unit: unit,
      conversion_factor: data.fetch(:conversion_factor),
      is_base_unit: data[:is_base_unit],
      is_sellable: data[:is_sellable],
      is_purchasable: data[:is_purchasable]
    )

    create_prices!(product_unit, data[:prices] || {})

    create_barcode!(
      product_unit,
      data[:is_base_unit]
    )
  end

  def create_prices!(product_unit, prices)
    prices.each do |currency_code, price_data|
      currency = Currency.active.find_by!(
        code: currency_code.to_s.upcase
      )

      price_data = price_data.to_h.symbolize_keys

      %w[purchase selling].each do |price_type|
        amount = price_data[price_type.to_sym]

        next if amount.nil? || amount.to_s.strip.empty?

        product_unit.product_unit_prices.create!(
          currency: currency,
          price_type: price_type,
          amount: amount,
          valid_from: Date.current,
          active: true
        )
      end
    end
  end

  def create_barcode!(product_unit, primary)
    attempts = 0

    begin
      attempts += 1

      Barcode.transaction(requires_new: true) do
        Barcode.create!(
          product: @product,
          product_unit: product_unit,
          code: BarcodeGenerator.generate,
          symbology: "CODE128",
          is_primary: primary,
          active: true
        )
      end

    rescue ActiveRecord::RecordNotUnique
      retry if attempts < 5
      raise
    end
  end
end
































































































































