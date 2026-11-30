
# app/models/product.rb

class Product < ApplicationRecord
  belongs_to :category
  belongs_to :tax_rate, optional: true

  has_many :inventory_movements,
           dependent: :restrict_with_error

  has_many :inventory_balances,
           dependent: :restrict_with_error

  has_many :product_translations,
           dependent: :destroy

  has_many :product_units,
           dependent: :restrict_with_error

  has_many :barcodes,
           dependent: :restrict_with_error

  validates :sku, presence: true, uniqueness: true

  def name_for(locale = I18n.locale)
    product_translations.find_by(locale: locale.to_s)&.name ||
      product_translations.find_by(locale: "en")&.name ||
      sku
  end
end


























