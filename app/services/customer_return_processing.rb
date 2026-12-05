class CustomerReturnProcessing
  class Error < StandardError; end

  def initialize(customer_return, warehouse: nil)
    @customer_return = customer_return
    @order = customer_return.order
    @warehouse = warehouse || Warehouse.active.first
  end

  def call
    raise Error, "Select at least one item to return." if @customer_return.return_items.empty?

    CustomerReturn.transaction do
      @customer_return.save!
      @customer_return.return_items.reload

      refund_amount = @customer_return.return_items.sum(:line_total).round(2)

      if refund_amount > @order.refundable_total
        raise Error, "The refund cannot be more than the remaining refundable balance."
      end

      @customer_return.update!(
        refund_amount: refund_amount,
        processed_at: Time.current
      )

      @order.update!(refunded_amount: @order.refunded_amount.to_d + refund_amount)

      restock_items!
    end

    @customer_return
  end

  private

  def restock_items!
    items_to_restock = @customer_return.return_items.select(&:restock?)
    return if items_to_restock.empty?
    return unless @order.fulfilled?

    raise Error, "Create an active warehouse before restocking returned items." unless @warehouse

    items_to_restock.each { |item| restock_item!(item) }
  end

  def restock_item!(item)
    return unless item.product.track_inventory?

    balance = InventoryBalance.lock.find_or_initialize_by(
      product: item.product,
      warehouse: @warehouse
    )

    balance.quantity = balance.quantity.to_d + item.base_quantity
    balance.average_cost = item.unit_price.to_d if balance.average_cost.to_d.zero?
    balance.save!

    InventoryMovement.create!(
      product: item.product,
      product_unit: item.product_unit,
      warehouse: @warehouse,
      currency: @order.currency,
      movement_type: "customer_return",
      status: "posted",
      quantity: item.quantity,
      base_quantity: item.base_quantity,
      unit_cost: item.unit_price,
      exchange_rate: 1,
      functional_cost: item.unit_price.to_d * item.base_quantity,
      reference_number: @customer_return.return_number,
      notes: "Customer return #{@customer_return.return_number} for order #{@order.order_number}",
      occurred_at: Time.current,
      posted_at: Time.current
    )
  end
end
