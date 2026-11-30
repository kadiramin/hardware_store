class Warehouse < ApplicationRecord
  has_many :inventory_movements,
           dependent: :restrict_with_error

  has_many :inventory_balances,
           dependent: :restrict_with_error

  validates :code, presence: true, uniqueness: true
  validates :name, presence: true

  scope :active, -> { where(active: true) }
end
