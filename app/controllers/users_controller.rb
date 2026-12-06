class UsersController < ApplicationController
  include Pagination

  before_action :set_user, only: %i[show edit update destroy]
  before_action :require_manager!, only: %i[index show]
  before_action :require_admin!, only: %i[new create edit update destroy]

  def index
    @query = params[:q].to_s.strip
    @role = params[:role].presence
    @status = params[:status].presence

    scope = User.search(@query)
    scope = scope.where(role: @role) if @role.present?
    scope = scope.where(active: @status == "active") if @status.in?(%w[active inactive])

    @employees = paginate(scope.order(:full_name), per_page: 12)

    @stats = {
      total: User.count,
      active: User.active.count,
      admins: User.where(role: "admin").count,
      managers: User.where(role: "manager").count,
      cashiers: User.where(role: "cashier").count
    }
  end

  def show
    @orders = @user.orders.includes(:customer, :currency).recent.limit(10)
    @returns = @user.customer_returns.recent.limit(10)
    @sales_total = @user.orders.where.not(status: "cancelled").sum(:total)
    @refunds_total = @user.customer_returns.sum(:refund_amount)
  end

  def new
    @user = User.new(active: true, role: "cashier")
  end

  def create
    @user = User.new(user_params)
    @user.role = protected_role if protected_role
    @user.active = active_param unless active_param.nil?

    if @user.save
      redirect_to employee_path(@user),
                  notice: helpers.t("flash.employee_created", name: @user.full_name)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    attributes = user_params
    attributes = attributes.except(:password, :password_confirmation) if attributes[:password].blank?

    unless @user == current_user
      attributes[:role] = protected_role if protected_role
      attributes[:active] = active_param unless active_param.nil?
    end

    if @user.update(attributes)
      redirect_to employee_path(@user), notice: helpers.t("flash.employee_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @user == current_user
      redirect_to employees_path, alert: helpers.t("flash.cannot_delete_self")
    elsif @user.orders.exists? || @user.customer_returns.exists?
      @user.update!(active: false)
      redirect_to employees_path,
                  notice: helpers.t("flash.employee_deactivated", name: @user.full_name)
    elsif @user.destroy
      redirect_to employees_path, notice: helpers.t("flash.employee_deleted")
    else
      redirect_to employees_path, alert: @user.errors.full_messages.to_sentence
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(
      :full_name,
      :email,
      :phone,
      :employee_number,
      :password,
      :password_confirmation
    )
  end

  # Role and active flag are assigned explicitly after authorization checks
  # instead of being mass-assigned through strong parameters.
  def protected_role
    role = params.dig(:user, :role)
    role if User::ROLES.include?(role)
  end

  def active_param
    active = params.dig(:user, :active)
    return nil if active.nil?

    ActiveModel::Type::Boolean.new.cast(active)
  end
end
