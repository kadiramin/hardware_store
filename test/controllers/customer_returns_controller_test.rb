require "test_helper"

class CustomerReturnsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @order = orders(:credit_order)
    @order_item = order_items(:credit_item)
    @balance = inventory_balances(:drill_stock)

    @order.update!(status: "fulfilled", fulfilled_at: Time.current)
  end

  test "accepting a return records a refund and restocks the item" do
    assert_difference([ "CustomerReturn.count", "ReturnItem.count" ], 1) do
      assert_difference("InventoryMovement.where(movement_type: 'customer_return').count", 1) do
        post order_returns_url(@order), params: {
          customer_return: {
            reason: "Damaged item",
            refund_method: "cash",
            return_items_attributes: [
              {
                order_item_id: @order_item.id,
                quantity: 1,
                restock: "1"
              }
            ]
          }
        }
      end
    end

    customer_return = CustomerReturn.order(:created_at).last

    assert_redirected_to return_url(customer_return)
    assert_equal 1500.to_d, customer_return.refund_amount
    assert_equal 1500.to_d, @order.reload.refunded_amount
    assert_equal @balance.quantity + 1.to_d, @balance.reload.quantity
  end

  test "cannot return more than the quantity sold" do
    assert_no_difference("CustomerReturn.count") do
      post order_returns_url(@order), params: {
        customer_return: {
          reason: "Too many",
          refund_method: "cash",
          return_items_attributes: [
            {
              order_item_id: @order_item.id,
              quantity: 3,
              restock: "1"
            }
          ]
        }
      }
    end

    assert_response :unprocessable_entity
  end

  test "cannot return an item without a reason" do
    assert_no_difference("CustomerReturn.count") do
      post order_returns_url(@order), params: {
        customer_return: {
          reason: "",
          refund_method: "cash",
          return_items_attributes: [
            {
              order_item_id: @order_item.id,
              quantity: 1
            }
          ]
        }
      }
    end

    assert_response :unprocessable_entity
  end

  test "the return register lists accepted returns" do
    customer_return = CustomerReturn.create!(
      order: @order,
      user: @signed_in_user,
      reason: "Wrong size",
      refund_method: "cash",
      refund_amount: 500,
      processed_at: Time.current,
      return_items_attributes: [
        { order_item_id: @order_item.id, quantity: 1 }
      ]
    )

    get returns_url

    assert_response :success
    assert_includes response.body, customer_return.return_number
  end
end
