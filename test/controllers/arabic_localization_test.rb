require "test_helper"

class ArabicLocalizationTest < ActionDispatch::IntegrationTest
  setup do
    @manager = User.create!(
      full_name: "Arabic Manager",
      email: "arabic-manager@test.local",
      role: "manager",
      active: true,
      password: "password123",
      password_confirmation: "password123"
    )
    sign_in @manager
  end

  test "main pages render in Arabic without missing translation errors" do
    paths = [
      root_path(locale: :ar),
      products_path(locale: :ar),
      product_path(products(:drill), locale: :ar),
      orders_path(locale: :ar),
      order_path(orders(:credit_order), locale: :ar),
      customers_path(locale: :ar),
      customer_path(customers(:ahmed), locale: :ar),
      returns_path(locale: :ar),
      employees_path(locale: :ar)
    ]

    paths.each do |path|
      get path
      assert_response :success, "Expected #{path} to render in Arabic"
      assert_includes response.body, "dir=\"rtl\""
    end
  end

  test "Arabic pages use Arabic-Indic digits" do
    get orders_path(locale: :ar)

    assert_response :success
    assert_match(/[٠-٩]/, response.body)
  end
end
