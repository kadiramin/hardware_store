class PaymentsController < ApplicationController
  before_action :set_order
  before_action :require_manager!, only: %i[destroy]

  def create
    @payment = @order.payments.new(payment_params)

    if @payment.save
      redirect_to order_path(@order),
                  notice: helpers.t("flash.payment_recorded",
                                  amount: helpers.number_to_currency(@payment.amount, unit: @order.currency.code))
    else
      redirect_to order_path(@order),
                  alert: @payment.errors.full_messages.to_sentence
    end
  end

  def destroy
    @payment = @order.payments.find(params[:id])
    @payment.destroy

    redirect_to order_path(@order), notice: helpers.t("flash.payment_removed")
  end

  private

  def set_order
    @order = Order.find(params[:order_id])
  end

  def payment_params
    params.require(:payment).permit(
      :amount,
      :payment_method,
      :paid_on,
      :reference,
      :notes
    )
  end
end
