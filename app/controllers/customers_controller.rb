class CustomersController < ApplicationController
  include Pagination

  before_action :set_customer, only: %i[show edit update destroy]
  before_action :require_manager!, only: %i[edit update destroy]

  def index
    @query = params[:q].to_s.strip
    @status = params[:status].presence
    @balance = params[:balance].presence

    scope = Customer.with_attached_id_photo.includes(:orders)

    scope = scope.search(@query)

    scope = case @status
    when "active" then scope.where(active: true)
    when "inactive" then scope.where(active: false)
    else scope
    end

    outstanding_customer_ids = Order.open_credit.select(:customer_id)

    scope = case @balance
    when "outstanding" then scope.where(id: outstanding_customer_ids)
    when "clear" then scope.where.not(id: outstanding_customer_ids)
    else scope
    end

    @customers = paginate(scope.order(created_at: :desc), per_page: 12)

    @stats = {
      total: Customer.count,
      active: Customer.where(active: true).count,
      outstanding: Order.open_credit.sum(:balance_due),
      with_balance: Customer.where(id: outstanding_customer_ids).count
    }
  end

  def show
    @orders = @customer.orders
                       .includes(:currency, order_items: { product_unit: %i[product unit] })
                       .recent
    @total_purchases = @customer.orders_total
    @outstanding = @customer.outstanding_balance
  end

  def new
    @customer = Customer.new(active: true)
  end

  def create
    @customer = Customer.new(customer_params)

    if @customer.save
      redirect_to customer_path(@customer),
                  notice: helpers.t("flash.customer_created", number: @customer.customer_number)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @customer.update(customer_params)
      redirect_to customer_path(@customer),
                  notice: helpers.t("flash.customer_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @customer.destroy
      redirect_to customers_path, notice: helpers.t("flash.customer_deleted")
    else
      redirect_to customer_path(@customer),
                  alert: @customer.errors.full_messages.to_sentence.presence ||
                         helpers.t("flash.customer_has_orders")
    end
  end

  private

  def set_customer
    @customer = Customer.with_attached_id_photo.find(params[:id])
  end

  def customer_params
    params.require(:customer).permit(
      :full_name,
      :full_name_ar,
      :phone,
      :phone_alt,
      :email,
      :id_type,
      :id_number,
      :date_of_birth,
      :address,
      :city,
      :district,
      :governorate,
      :postal_code,
      :occupation,
      :notes,
      :active,
      :credit_limit,
      :opening_balance,
      :id_photo
    )
  end
end
