
class ProductsController < ApplicationController
  before_action :set_product, only: %i[show edit update destroy]

  def index
    @products = Product.includes(
      :product_translations,
      :category,
      product_units: [
        :unit,
        :barcodes,
        :product_unit_prices
      ]
    ).order(created_at: :desc)
  end

  def show
    @translations = @product.product_translations
    @product_units = @product.product_units.includes(
      :unit,
      :barcodes,
      :product_unit_prices
    )
  end

  def new
    redirect_to new_product_registration_path
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to product_path(@product),
                  notice: "Product updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @product.destroy
      redirect_to products_path,
                  notice: "Product deleted successfully."
    else
      redirect_to product_path(@product),
                  alert: @product.errors.full_messages.to_sentence
    end
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(
      :active,
      :track_inventory,
      :notes
    )
  end
end

