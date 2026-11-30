
# app/models/unit.rb
class Unit < ApplicationRecord
  has_many :unit_translations, dependent: :destroy

  has_many :product_units,
           dependent: :restrict_with_error

  validates :code, presence: true, uniqueness: true

  def name_for(locale = I18n.locale)
    unit_translations.find_by(locale: locale.to_s)&.name ||
      unit_translations.find_by(locale: "en")&.name ||
      code
  end
end

