
class ApplicationController < ActionController::Base
  before_action :set_locale
  before_action :load_base_currency

  private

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
end













