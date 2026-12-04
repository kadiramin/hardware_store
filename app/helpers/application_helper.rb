module ApplicationHelper
  def money(amount, currency = nil)
    code = currency.respond_to?(:code) ? currency.code : currency.to_s.presence
    precision = currency.respond_to?(:decimal_places) ? currency.decimal_places : 2

    number_to_currency(
      amount.to_d,
      unit: code,
      precision: precision,
      delimiter: ",",
      separator: ".",
      format: "%n %u"
    )
  end

  def order_payment_label(order)
    order.full_payment? ? "Full payment" : "Credit"
  end
end
