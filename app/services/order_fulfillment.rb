class OrderFulfillment
  class Error < StandardError; end

  def initialize(order, warehouse: nil)
    @order = order
    @warehouse = warehouse || Warehouse.active.first
  end

  def call
    raise Error, I18n.t("service_errors.order_already_fulfilled") if @order.fulfilled?
    raise Error, I18n.t("service_errors.order_cancelled_fulfill") if @order.cancelled?
    raise Error, I18n.t("service_errors.order_no_products") if @order.order_items.empty?
    raise Error, I18n.t("service_errors.no_active_warehouse") unless @warehouse

    Order.transaction do
      @order.order_items.includes(product_unit: :product).each do |item|
        next unless item.product.track_inventory?

        post_sale_movement!(item)
      end

      @order.update!(
        status: "fulfilled",
        fulfilled_at: Time.current
      )
    end
  end

  private

  def post_sale_movement!(item)
    balance = InventoryBalance.lock.find_or_initialize_by(
      product: item.product,
      warehouse: @warehouse
    )

    balance.quantity = balance.quantity.to_d - item.base_quantity
    balance.average_cost ||= 0

    if balance.quantity.negative?
      raise Error, I18n.t("service_errors.not_enough_stock",
                          product: item.product_name,
                          available: format_quantity(balance.quantity + item.base_quantity),
                          required: format_quantity(item.base_quantity))
    end

    balance.save!

    InventoryMovement.create!(
      product: item.product,
      product_unit: item.product_unit,
      warehouse: @warehouse,
      currency: @order.currency,
      movement_type: "sale",
      status: "posted",
      quantity: item.quantity,
      base_quantity: item.base_quantity,
      unit_cost: item.unit_price,
      exchange_rate: 1,
      functional_cost: item.unit_price.to_d * item.base_quantity,
      reference_number: @order.order_number,
      notes: "Sale for order #{@order.order_number}",
      occurred_at: @order.order_date.beginning_of_day,
      posted_at: Time.current
    )
  end

  def format_quantity(value)
    format("%.3f", value).sub(/\.?0+\z/, "")
  end
end
