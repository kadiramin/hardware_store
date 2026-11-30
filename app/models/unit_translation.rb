
# app/models/unit_translation.rb
class UnitTranslation < ApplicationRecord
  belongs_to :unit

  validates :locale,
            presence: true,
            inclusion: { in: %w[en ar] }

  validates :name, presence: true

  validates :locale, uniqueness: { scope: :unit_id }
end









