class OrdersController < ApplicationController
  include Pagination

  before_action :set_order, only: %i[show edit update destroy fulfill cancel invoice]
  before_action :load_form_data, only: %i[new create edit update]
  before_action :require_manager!, only: %i[edit update destroy cancel]

  def index
    @query = params[:q].to_s.strip
    @status = params[:status].presence
    @payment_type = params[:payment_type].presence
    @payment_status = params[:payment_status].presence

    scope = Order.includes(:customer, :currency, :order_items).search(@query).recent

    scope = scope.where(status: @status) if @status.present?
    scope = scope.where(payment_type: @payment_type) if @payment_type.present?
    scope = scope.where(payment_status: @payment_status) if @payment_status.present?

    @orders = paginate(scope, per_page: 12)

    @stats = {
      total: Order.count,
      sales: Order.where.not(status: "cancelled").sum(:total),
      refunds: Order.sum(:refunded_amount),
      credit_outstanding: Order.open_credit.sum(:balance_due),
      unpaid_count: Order.where(payment_status: %w[unpaid partial]).where.not(status: "cancelled").count
    }
  end

  def show
    @payment = Payment.new(order: @order, paid_on: Date.current)
    @customer_returns = @order.customer_returns.includes(:user, :return_items).recent
  end

  def invoice
    @summary = params[:summary].present?
    render :invoice, layout: "invoice"
  end

  def new
    @order = Order.new(
      order_date: Date.current,
      status: "confirmed",
      payment_type: "full",
      currency: Currency.find_by(is_base: true) || Currency.active.order(:code).first,
      customer_id: params[:customer_id]
    )

    @order.order_items.build
  end

  def create
    @order = Order.new(order_params)
    @order.user = current_user

    if @order.save
      record_initial_payment

      redirect_to order_path(@order),
                  notice: helpers.t("flash.order_created", number: @order.order_number)
    else
      @order.order_items.build if @order.order_items.empty?
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @order.order_items.build if @order.order_items.empty?
  end

  def update
    if @order.update(order_params)
      redirect_to order_path(@order), notice: helpers.t("flash.order_updated")
    else
      @order.order_items.build if @order.order_items.empty?
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @order.destroy
      redirect_to orders_path, notice: helpers.t("flash.order_deleted")
    else
      redirect_to order_path(@order),
                  alert: @order.errors.full_messages.to_sentence
    end
  end

  def fulfill
    OrderFulfillment.new(@order).call

    redirect_to order_path(@order),
                notice: helpers.t("flash.order_fulfilled")
  rescue OrderFulfillment::Error => e
    redirect_to order_path(@order), alert: e.message
  end

  def cancel
    if @order.fulfilled?
      redirect_to order_path(@order),
                  alert: helpers.t("flash.fulfilled_cannot_cancel")
    else
      @order.update(status: "cancelled")
      redirect_to order_path(@order), notice: helpers.t("flash.order_cancelled")
    end
  end

  private

  def set_order
    @order = Order.includes(
      :customer,
      :currency,
      :payments,
      order_items: { product_unit: %i[product unit] }
    ).find(params[:id])
  end

  def load_form_data
    @customers = Customer.order(:full_name)
    @currencies = Currency.active.order(:code)

    @sellable_units = ProductUnit
                      .sellable
                      .joins(:product)
                      .where(products: { active: true })
                      .includes(:unit, { product_unit_prices: :currency }, product: :product_translations)
                      .order("products.sku")
  end

  def order_params
    params.require(:order).permit(
      :customer_id,
      :currency_id,
      :order_date,
      :due_date,
      :status,
      :payment_type,
      :discount_amount,
      :tax_amount,
      :reference_number,
      :notes,
      :number_prefix,
      :walk_in_customer_name,
      :walk_in_customer_phone,
      order_items_attributes: %i[
        id
        product_unit_id
        description
        quantity
        unit_price
        _destroy
      ]
    )
  end

  def record_initial_payment
    amount = params.dig(:order, :initial_payment).to_d
    return unless amount.positive? && @order.credit?

    payment = @order.payments.create!(
      amount: [ amount, @order.balance_due ].min,
      payment_method: params.dig(:order, :initial_payment_method).presence || "cash",
      paid_on: @order.order_date,
      notes: "Initial payment recorded with the order."
    )

    @order.recalculate_payments!
    payment
  rescue ActiveRecord::RecordInvalid => e
    flash[:alert] = helpers.t("flash.initial_payment_failed",
                              errors: e.record.errors.full_messages.to_sentence)
  end
end
