require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @product = products(:drill)
  end

  test "should get index" do
    get products_url
    assert_response :success
    assert_includes response.body, "Electric Drill"
  end

  test "should search products by english name" do
    get products_url(q: "Electric")
    assert_response :success
    assert_includes response.body, "Electric Drill"
  end

  test "should search products by arabic name" do
    get products_url(q: "مثقاب")
    assert_response :success
    assert_includes response.body, "Electric Drill"
  end

  test "should search products by sku" do
    get products_url(q: @product.sku)
    assert_response :success
    assert_includes response.body, "Electric Drill"
  end

  test "should search products by barcode" do
    get products_url(q: "200000000001")
    assert_response :success
    assert_includes response.body, "Electric Drill"
  end

  test "should filter products by category" do
    get products_url(category_id: categories(:tools).id)
    assert_response :success
    assert_includes response.body, "Electric Drill"
  end

  test "should filter products by active status" do
    get products_url(status: "active")
    assert_response :success
    assert_includes response.body, "Electric Drill"

    get products_url(status: "inactive")
    assert_response :success
    assert_not_includes response.body, "Electric Drill"
  end

  test "should filter products by inventory tracking" do
    get products_url(inventory: "tracked")
    assert_response :success
    assert_includes response.body, "Electric Drill"

    @product.update!(track_inventory: false)

    get products_url(inventory: "untracked")
    assert_response :success
    assert_includes response.body, "Electric Drill"
  end

  test "new redirects to product registration" do
    get new_product_url
    assert_redirected_to new_product_registration_url
  end

  test "should get show" do
    get product_url(@product)
    assert_response :success
  end

  test "should get edit" do
    get edit_product_url(@product)
    assert_response :success
  end

  test "should update product" do
    patch product_url(@product), params: {
      product: {
        active: false,
        track_inventory: false,
        notes: "Updated notes",
        product_translations_attributes: [
          { id: product_translations(:drill_en).id, name: "Updated Drill" }
        ]
      }
    }

    assert_redirected_to product_url(@product)
    @product.reload
    assert_not @product.active?
    assert_not @product.track_inventory?
    assert_equal "Updated notes", @product.notes
    assert_equal "Updated Drill", @product.product_translations.find_by(locale: "en").name
  end

  test "should destroy product" do
    product = Product.create!(
      category: categories(:tools),
      sku: "HW-DELETE-0001",
      active: true,
      track_inventory: false
    )

    assert_difference("Product.count", -1) do
      delete product_url(product)
    end

    assert_redirected_to products_url
  end
end
