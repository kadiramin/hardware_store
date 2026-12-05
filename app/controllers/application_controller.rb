class ApplicationController < ActionController::Base
  layout :application_layout

  before_action :authenticate_user!, unless: :devise_controller?
  before_action :set_locale
  before_action :load_base_currency

  private

  def application_layout
    controller_path.start_with?("devise/") ? "auth" : "application"
  end

  def load_base_currency
    @base_currency = Currency.find_by(is_base: true)
  end

  def set_locale
    requested_locale = params[:locale].presence

    I18n.locale =
      if I18n.available_locales.map(&:to_s).include?(requested_locale)
        requested_locale
      else
        I18n.default_locale
      end
  end

  def default_url_options
    { locale: I18n.locale }
  end

  # Cashiers can create sales, but only managers and admins can change
  # catalogue data, cancel orders, handle returns or issue refunds.
  def require_manager!
    return if current_user&.manager_or_admin?

    redirect_to root_path, alert: "Only a manager or admin can perform that action."
  end

  def require_admin!
    return if current_user&.admin?

    redirect_to root_path, alert: "Only an admin can manage employee accounts."
  end
end
