module OrdersHelper
  def product_unit_options(product_units)
    product_units.map do |product_unit|
      prices = product_unit.product_unit_prices.each_with_object({}) do |price, result|
        result[price.currency.code] = price.amount.to_f
      end

      label = [
        product_unit.product.name_for,
        product_unit.unit.name_for,
        "(#{product_unit.product.sku})"
      ].join(" ")

      [ label, product_unit.id, { data: { prices: prices.to_json } } ]
    end
  end

  def order_payment_method_options
    Payment::PAYMENT_METHODS.map do |method|
      [ I18n.t("payment_methods.#{method}", default: method.humanize), method ]
    end
  end
end
