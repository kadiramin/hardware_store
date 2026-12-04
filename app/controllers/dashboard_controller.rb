class DashboardController < ApplicationController
  def index
    @product_count = Product.count
    @customer_count = Customer.count
    @order_count = Order.count
    @inventory_count = InventoryBalance.count

    @sales_total = Order.where.not(status: "cancelled").sum(:total)
    @credit_outstanding = Order.open_credit.sum(:balance_due)
    @unpaid_orders = Order.where(payment_status: %w[unpaid partial])
                          .where.not(status: "cancelled")
                          .count

    @recent_orders = Order.includes(:customer, :currency)
                          .recent
                          .limit(6)

    @low_stock = InventoryBalance
                 .includes(:product, :warehouse)
                 .where("quantity <= ?", 5)
                 .order(:quantity)
                 .limit(5)

    @base_currency = Currency.base_currency
  rescue ActiveRecord::RecordNotFound
    @base_currency = nil
  end
end
