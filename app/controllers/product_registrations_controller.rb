class ProductRegistrationsController < ApplicationController
  before_action :require_manager!
  before_action :load_form_data, only: [ :new, :create ]

  def new
  end

  def create
    @product = ProductRegistration.new(
      product_registration_params
    ).call

    redirect_to product_path(@product),
                notice: helpers.t("flash.product_registered", sku: @product.sku)

  rescue ActiveRecord::RecordInvalid => e
    @errors = e.record.errors.full_messages
    render :new, status: :unprocessable_entity

  rescue ActiveRecord::RecordNotFound, ArgumentError => e
    @errors = [ e.message ]
    render :new, status: :unprocessable_entity
  end

  private

  def load_form_data
    @categories = Category.where(active: true)
                          .includes(:category_translations)

    @tax_rates = TaxRate.active
    @currencies = Currency.active
    @units = Unit.where(active: true)
                 .includes(:unit_translations)
  end


def product_registration_params
  params.permit(
    :category_code,
    :tax_rate_code,
    :track_inventory,
    :notes,
    translations: {},
    units: {}
  ).to_h.deep_symbolize_keys
end
end
