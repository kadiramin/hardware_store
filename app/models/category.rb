
# app/models/category.rb
class Category < ApplicationRecord
  belongs_to :parent,
             class_name: "Category",
             optional: true

  has_many :children,
           class_name: "Category",
           foreign_key: :parent_id,
           dependent: :restrict_with_error

  has_many :category_translations,
           dependent: :destroy

  has_many :products,
           dependent: :restrict_with_error

  validates :code, presence: true, uniqueness: true

  def name_for(locale = I18n.locale)
    category_translations.find_by(locale: locale.to_s)&.name ||
      category_translations.find_by(locale: "en")&.name ||
      code
  end
end

