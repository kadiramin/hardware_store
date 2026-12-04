require "test_helper"

class OrdersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @order = orders(:credit_order)
    @customer = customers(:ahmed)
    @product_unit = product_units(:drill_piece)
    @currency = currencies(:iqd)
  end

  test "should get index" do
    get orders_url
    assert_response :success
    assert_includes response.body, @order.order_number
  end

  test "should search orders by order number" do
    get orders_url(q: @order.order_number)
    assert_response :success
    assert_includes response.body, @order.order_number
  end

  test "should search orders by customer name" do
    get orders_url(q: @customer.full_name)
    assert_response :success
    assert_includes response.body, @order.order_number
  end

  test "should filter orders by payment type" do
    get orders_url(payment_type: "credit")
    assert_response :success
    assert_includes response.body, @order.order_number
  end

  test "should filter orders by payment status" do
    get orders_url(payment_status: "unpaid")
    assert_response :success
    assert_includes response.body, @order.order_number
  end

  test "should get show" do
    get order_url(@order)
    assert_response :success
  end

  test "should get new" do
    get new_order_url(customer_id: @customer.id)
    assert_response :success
  end

  test "should create full-payment order and mark it paid" do
    assert_difference("Order.count") do
      post orders_url, params: {
        order: {
          customer_id: @customer.id,
          currency_id: @currency.id,
          order_date: Date.current,
          status: "confirmed",
          payment_type: "full",
          order_items_attributes: [
            {
              product_unit_id: @product_unit.id,
              quantity: 2,
              unit_price: 1500
            }
          ]
        }
      }
    end

    created = Order.order(:created_at).last

    assert_redirected_to order_url(created)
    assert created.full_payment?
    assert_equal created.total, created.amount_paid
    assert_equal 0.to_d, created.balance_due
    assert_equal "paid", created.payment_status
  end

  test "should create credit order with initial payment" do
    assert_difference("Order.count") do
      post orders_url, params: {
        order: {
          customer_id: @customer.id,
          currency_id: @currency.id,
          order_date: Date.current,
          status: "confirmed",
          payment_type: "credit",
          initial_payment: 1000,
          initial_payment_method: "cash",
          order_items_attributes: [
            {
              product_unit_id: @product_unit.id,
              quantity: 2,
              unit_price: 1500
            }
          ]
        }
      }
    end

    created = Order.order(:created_at).last

    assert created.credit?
    assert_equal 3000.to_d, created.total
    assert_equal 1000.to_d, created.amount_paid
    assert_equal 2000.to_d, created.balance_due
    assert_equal "partial", created.payment_status
  end

  test "should update order" do
    patch order_url(@order), params: {
      order: {
        status: "confirmed",
        notes: "Updated order notes"
      }
    }

    assert_redirected_to order_url(@order)
    assert_equal "Updated order notes", @order.reload.notes
  end

  test "should record payment" do
    assert_difference("Payment.count") do
      post order_payments_url(@order), params: {
        payment: {
          amount: 500,
          payment_method: "cash",
          paid_on: Date.current
        }
      }
    end

    @order.reload
    assert_equal 500.to_d, @order.amount_paid
    assert_equal 2500.to_d, @order.balance_due
    assert_equal "partial", @order.payment_status
  end

  test "should remove payment" do
    payment = @order.payments.create!(
      amount: 500,
      payment_method: "cash",
      paid_on: Date.current
    )

    assert_difference("Payment.count", -1) do
      delete order_payment_url(@order, payment)
    end

    @order.reload
    assert_equal 0.to_d, @order.amount_paid
    assert_equal 3000.to_d, @order.balance_due
    assert_equal "unpaid", @order.payment_status
  end

  test "fulfill deducts stock and records a sale movement" do
    balance_before = InventoryBalance.find_by(
      product: products(:drill),
      warehouse: warehouses(:main)
    ).quantity

    assert_difference("InventoryMovement.where(movement_type: 'sale').count") do
      patch fulfill_order_url(@order)
    end

    assert_redirected_to order_url(@order)
    @order.reload
    assert @order.fulfilled?
    assert_not_nil @order.fulfilled_at

    balance_after = InventoryBalance.find_by(
      product: products(:drill),
      warehouse: warehouses(:main)
    ).quantity

    assert_equal balance_before - 2, balance_after
  end

  test "cannot fulfill an order without enough stock" do
    InventoryBalance.find_by(
      product: products(:drill),
      warehouse: warehouses(:main)
    ).update!(quantity: 0)

    patch fulfill_order_url(@order)

    assert_redirected_to order_url(@order)
    assert_includes flash[:alert], "Not enough stock"
    assert_not @order.reload.fulfilled?
  end

  test "should cancel an order" do
    patch cancel_order_url(@order)

    assert_redirected_to order_url(@order)
    assert @order.reload.cancelled?
  end

  test "should destroy order" do
    assert_difference("Order.count", -1) do
      delete order_url(@order)
    end

    assert_redirected_to orders_url
  end
end
