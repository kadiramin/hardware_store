class CustomerReturnsController < ApplicationController
  include Pagination

  before_action :require_manager!
  before_action :set_return, only: %i[show]
  before_action :set_order, only: %i[new create]
  before_action :ensure_order_can_be_returned, only: %i[new create]

  def index
    @query = params[:q].to_s.strip

    scope = CustomerReturn.includes(:user, :order, order: :customer).recent
    scope = search_returns(scope, @query)

    @returns = paginate(scope, per_page: 12)

    @stats = {
      total: CustomerReturn.count,
      refunded: CustomerReturn.sum(:refund_amount),
      items: ReturnItem.sum(:quantity),
      this_month: CustomerReturn.where(processed_at: Time.current.all_month).sum(:refund_amount)
    }
  end

  def show
  end

  def new
    @customer_return = @order.customer_returns.new(user: current_user)
    build_return_items(@customer_return)
  end

  def create
    @customer_return = @order.customer_returns.new(customer_return_params)
    @customer_return.user = current_user
    @customer_return.processed_at = Time.current

    CustomerReturnProcessing.new(@customer_return).call

    redirect_to return_path(@customer_return),
                notice: "Return #{@customer_return.return_number} was accepted and the refund was recorded."
  rescue ActiveRecord::RecordInvalid => e
    @customer_return = e.record
    @customer_return.user = current_user
    @customer_return.processed_at = Time.current
    build_return_items(@customer_return)
    render :new, status: :unprocessable_entity
  rescue CustomerReturnProcessing::Error => e
    @customer_return = @order.customer_returns.new(customer_return_params)
    @customer_return.user = current_user
    @customer_return.processed_at = Time.current
    @customer_return.errors.add(:base, e.message)
    build_return_items(@customer_return)
    render :new, status: :unprocessable_entity
  end

  private

  def build_return_items(customer_return)
    existing_order_item_ids = customer_return.return_items.map(&:order_item_id)

    @order.order_items.includes(product_unit: %i[product unit]).each do |item|
      next unless item.returnable?
      next if existing_order_item_ids.include?(item.id)

      customer_return.return_items.build(order_item: item, restock: true)
    end
  end

  def set_return
    @customer_return = CustomerReturn.includes(
      :user,
      :order,
      return_items: { order_item: { product_unit: %i[product unit] } }
    ).find(params[:id])
  end

  def set_order
    @order = Order.includes(:customer, order_items: { product_unit: %i[product unit] }).find(params[:order_id])
  end

  def ensure_order_can_be_returned
    return unless @order.cancelled?

    redirect_to order_path(@order), alert: "Cancelled orders cannot be returned."
  end

  def search_returns(scope, query)
    return scope if query.blank?

    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query)}%"

    scope.joins(order: :customer).where(
      <<~SQL.squish,
        customer_returns.return_number ILIKE :q OR
        orders.order_number ILIKE :q OR
        customers.full_name ILIKE :q OR
        customers.phone ILIKE :q
      SQL
      q: pattern
    )
  end

  def customer_return_params
    params.require(:customer_return).permit(
      :reason,
      :refund_method,
      :notes,
      return_items_attributes: %i[order_item_id quantity restock]
    )
  end
end
