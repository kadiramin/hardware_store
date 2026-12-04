require "test_helper"

class CustomersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @customer = customers(:ahmed)
  end

  test "should get index" do
    get customers_url
    assert_response :success
    assert_includes response.body, @customer.full_name
  end

  test "should search customers by name" do
    get customers_url(q: "Ahmed")
    assert_response :success
    assert_includes response.body, @customer.full_name
  end

  test "should search customers by phone" do
    get customers_url(q: @customer.phone)
    assert_response :success
    assert_includes response.body, @customer.full_name
  end

  test "should filter customers by active status" do
    get customers_url(status: "active")
    assert_response :success
    assert_includes response.body, @customer.full_name
  end

  test "should filter customers with outstanding balances" do
    get customers_url(balance: "outstanding")
    assert_response :success
    assert_includes response.body, @customer.full_name
  end

  test "should get show" do
    get customer_url(@customer)
    assert_response :success
  end

  test "should get new" do
    get new_customer_url
    assert_response :success
  end

  test "should create customer" do
    assert_difference("Customer.count") do
      post customers_url, params: {
        customer: {
          full_name: "New Customer",
          full_name_ar: "زبون جديد",
          phone: "07709999999",
          city: "Baghdad",
          active: "1"
        }
      }
    end

    assert_redirected_to customer_url(Customer.order(:created_at).last)
  end

  test "should get edit" do
    get edit_customer_url(@customer)
    assert_response :success
  end

  test "should update customer" do
    patch customer_url(@customer), params: {
      customer: { full_name: "Ahmed Ali Updated" }
    }

    assert_redirected_to customer_url(@customer)
    assert_equal "Ahmed Ali Updated", @customer.reload.full_name
  end

  test "should destroy customer" do
    other = Customer.create!(
      full_name: "Delete Me",
      phone: "07700000000",
      active: true
    )

    assert_difference("Customer.count", -1) do
      delete customer_url(other)
    end

    assert_redirected_to customers_url
  end
end
