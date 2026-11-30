
# app/models/product_translation.rb
class ProductTranslation < ApplicationRecord
  belongs_to :product

  validates :locale, presence: true,
                     inclusion: { in: %w[en ar] }

  validates :name, presence: true
  validates :locale, uniqueness: { scope: :product_id }
end

