require "test_helper"

class AuthorizationTest < ActionDispatch::IntegrationTest
  setup do
    @order = orders(:credit_order)
    @product_unit = product_units(:drill_piece)
    @customer = customers(:ahmed)
    @currency = currencies(:iqd)

    @cashier = User.create!(
      full_name: "Counter Cashier",
      email: "cashier@test.local",
      role: "cashier",
      active: true,
      password: "password123",
      password_confirmation: "password123"
    )

    @manager = User.create!(
      full_name: "Store Manager",
      email: "manager@test.local",
      role: "manager",
      active: true,
      password: "password123",
      password_confirmation: "password123"
    )
  end

  test "guests are redirected to sign in" do
    sign_out @signed_in_user

    get orders_url

    assert_redirected_to new_user_session_url
  end

  test "a cashier can view the catalogue but cannot edit products" do
    sign_in_as(@cashier)

    get products_url
    assert_response :success

    get edit_product_url(products(:drill))
    assert_redirected_to root_url
  end

  test "a cashier can create a sale" do
    sign_in_as(@cashier)

    assert_difference("Order.count") do
      post orders_url, params: {
        order: {
          customer_id: @customer.id,
          currency_id: @currency.id,
          order_date: Date.current,
          status: "confirmed",
          payment_type: "full",
          order_items_attributes: [
            { product_unit_id: @product_unit.id, quantity: 1, unit_price: 1500 }
          ]
        }
      }
    end

    created = Order.order(:created_at).last
    assert_redirected_to order_url(created)
    assert_equal @cashier, created.user
  end

  test "a cashier cannot edit or cancel a sale" do
    sign_in_as(@cashier)

    get edit_order_url(@order)
    assert_redirected_to root_url

    patch cancel_order_url(@order)
    assert_redirected_to root_url
    assert_not @order.reload.cancelled?
  end

  test "a cashier cannot access returns or employee accounts" do
    sign_in_as(@cashier)

    get returns_url
    assert_redirected_to root_url

    get new_order_return_url(@order)
    assert_redirected_to root_url

    get employees_url
    assert_redirected_to root_url
  end

  test "a cashier can print an invoice" do
    sign_in_as(@cashier)

    get invoice_order_url(@order)

    assert_response :success
    assert_includes response.body, @order.order_number
  end

  test "a manager can open the return form" do
    sign_in_as(@manager)

    get new_order_return_url(@order)

    assert_response :success
  end

  test "a manager can view employees but not create them" do
    sign_in_as(@manager)

    get employees_url
    assert_response :success

    get new_employee_url
    assert_redirected_to root_url
  end

  private

  def sign_in_as(user)
    sign_out @signed_in_user
    sign_in user
  end
end
