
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

  accepts_nested_attributes_for :product_translations,
                                reject_if: :all_blank

  validates :sku, presence: true, uniqueness: true

  scope :active, -> { where(active: true) }
  scope :search, lambda { |query|
    next all if query.blank?

    pattern = "%#{sanitize_sql_like(query.to_s.strip)}%"

    left_joins(:product_translations, product_units: :barcodes)
      .where(
        <<~SQL.squish,
          products.sku ILIKE :q OR
          product_translations.name ILIKE :q OR
          product_translations.description ILIKE :q OR
          barcodes.code ILIKE :q
        SQL
        q: pattern
      )
      .distinct
  }

  def name_for(locale = I18n.locale)
    product_translations.find_by(locale: locale.to_s)&.name ||
      product_translations.find_by(locale: "en")&.name ||
      sku
  end
end


























