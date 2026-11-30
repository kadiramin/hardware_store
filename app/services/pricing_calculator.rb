
class PricingCalculator
  Result = Data.define(
    :net_amount,
    :tax_amount,
    :gross_amount
  )

  def self.calculate(amount:, tax_rate:, price_mode:, currency:)
    amount = BigDecimal(amount.to_s)
    tax_rate = BigDecimal(tax_rate.to_s)

    raise ArgumentError, "Amount cannot be negative" if amount.negative?
    raise ArgumentError, "Tax rate cannot be negative" if tax_rate.negative?
    raise ArgumentError, "Invalid price mode" unless %w[inclusive exclusive].include?(price_mode)

    factor = BigDecimal("1") + tax_rate / 100

    if price_mode == "exclusive"
      net = amount
      gross = amount * factor
    else
      gross = amount
      net = amount / factor
    end

    precision = currency.decimal_places

    net = net.round(precision)
    gross = gross.round(precision)
    tax = (gross - net).round(precision)

    Result.new(
      net_amount: net,
      tax_amount: tax,
      gross_amount: gross
    )
  end
end

