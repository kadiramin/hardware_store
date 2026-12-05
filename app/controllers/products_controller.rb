class ProductsController < ApplicationController
  include Pagination

  before_action :set_product, only: %i[show edit update destroy]
  before_action :require_manager!, only: %i[edit update destroy]

  def index
    @query = params[:q].to_s.strip
    @category_id = params[:category_id].presence
    @status = params[:status].presence
    @inventory = params[:inventory].presence

    scope = Product
            .includes(
              :product_translations,
              { category: :category_translations },
              product_units: [ :unit, :barcodes, { product_unit_prices: :currency } ]
            )
            .search(@query)

    scope = scope.where(category_id: @category_id) if @category_id.present?

    scope = case @status
    when "active" then scope.where(active: true)
    when "inactive" then scope.where(active: false)
    else scope
    end

    scope = case @inventory
    when "tracked" then scope.where(track_inventory: true)
    when "untracked" then scope.where(track_inventory: false)
    else scope
    end

    @products = paginate(scope.order(created_at: :desc), per_page: 12)
    @categories = Category.includes(:category_translations).order(:position, :code)

    @stats = {
      total: Product.count,
      active: Product.where(active: true).count,
      tracked: Product.where(track_inventory: true).count,
      filtered: @total_count
    }
  end

  def show
    @translations = @product.product_translations.order(:locale)
    @product_units = @product.product_units.includes(
      :unit,
      :barcodes,
      product_unit_prices: :currency
    )
    @inventory_balances = @product.inventory_balances.includes(:warehouse)
    @total_stock = @inventory_balances.sum(:quantity)
  end

  def new
    redirect_to new_product_registration_path
  end

  def edit
    ensure_translations
  end

  def update
    if @product.update(product_params)
      redirect_to product_path(@product),
                  notice: helpers.t("flash.product_updated")
    else
      ensure_translations
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @product.destroy
      redirect_to products_path,
                  notice: helpers.t("flash.product_deleted")
    else
      redirect_to product_path(@product),
                  alert: @product.errors.full_messages.to_sentence
    end
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def ensure_translations
    %w[en ar].each do |locale|
      next if @product.product_translations.any? { |translation| translation.locale == locale }

      @product.product_translations.build(locale: locale)
    end
  end

  def product_params
    params.require(:product).permit(
      :active,
      :track_inventory,
      :notes,
      product_translations_attributes: %i[id locale name description]
    )
  end
end
