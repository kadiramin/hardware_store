
class TaxRate < ApplicationRecord
  has_many :products, dependent: :restrict_with_error

  validates :code, presence: true, uniqueness: true
  validates :name, presence: true

  validates :rate,
            numericality: {
              greater_than_or_equal_to: 0,
              less_than_or_equal_to: 100
            }

  validate :valid_effective_dates

  scope :active, -> { where(active: true) }

  private

  def valid_effective_dates
    return if effective_from.blank? || effective_until.blank?

    if effective_until < effective_from
      errors.add(:effective_until, "must be after the start date")
    end
  end
end

