module ApplicationHelper
  ARABIC_INDIC_DIGITS = %w[٠ ١ ٢ ٣ ٤ ٥ ٦ ٧ ٨ ٩].freeze
  RTL_LOCALES = %i[ar fa ckb].freeze

  def rtl_locale?(locale = I18n.locale)
    RTL_LOCALES.include?(locale.to_sym)
  end

  def money(amount, currency = nil)
    code = currency.respond_to?(:code) ? currency.code : currency.to_s.presence
    precision = currency.respond_to?(:decimal_places) ? currency.decimal_places : 2

    number_to_currency(
      amount.to_d,
      unit: code,
      precision: precision,
      format: "%n %u"
    )
  end

  def order_payment_label(order)
    order.full_payment? ? t("status.full_payment") : t("status.credit")
  end

  # Arabic-Indic numerals are used across the Arabic interface.
  def localize_digits(value)
    return value unless I18n.locale == :ar
    return value unless value.is_a?(String) || value.is_a?(Numeric)

    value.to_s.tr("0123456789", ARABIC_INDIC_DIGITS.join)
  end

  def l(object, **options)
    localize_digits(super)
  end

  def localize(object, **options)
    localize_digits(super)
  end

  def t(key, **options)
    localize_digits(super)
  end

  def translate(key, **options)
    localize_digits(super)
  end

  def number_with_delimiter(number, options = {})
    localize_digits(super)
  end

  def number_with_precision(number, options = {})
    localize_digits(super)
  end

  def number_to_currency(number, options = {})
    localize_digits(super)
  end

  def number_to_human_size(number, options = {})
    localize_digits(super)
  end

  def number_to_percentage(number, options = {})
    localize_digits(super)
  end
end
