class User < ApplicationRecord
  ROLES = %w[admin manager cashier].freeze

  # Public sign-up is intentionally disabled: accounts are created by an admin
  # from the Employees screen, or seeded from the values in .env.
  devise :database_authenticatable, :recoverable, :rememberable, :validatable,
         :trackable

  has_many :orders, dependent: :nullify
  has_many :customer_returns, dependent: :nullify
  has_many :return_items, through: :customer_returns

  before_validation :assign_employee_number, on: :create
  before_validation :normalize_email

  validates :full_name, presence: true, length: { maximum: 120 }
  validates :role, inclusion: { in: ROLES }
  validates :employee_number, presence: true, uniqueness: true
  validates :phone, length: { maximum: 40 }, allow_blank: true

  scope :active, -> { where(active: true) }
  scope :search, lambda { |query|
    next all if query.blank?

    pattern = "%#{sanitize_sql_like(query.to_s.strip)}%"

    where(
      <<~SQL.squish,
        users.full_name ILIKE :q OR
        users.email ILIKE :q OR
        users.phone ILIKE :q OR
        users.employee_number ILIKE :q
      SQL
      q: pattern
    )
  }

  def admin?
    role == "admin"
  end

  def manager?
    role == "manager"
  end

  def cashier?
    role == "cashier"
  end

  def manager_or_admin?
    admin? || manager?
  end

  def role_label
    I18n.t("roles.#{role}", default: role.humanize)
  end

  def initials
    full_name.to_s.split.first(2).map { |part| part[0] }.join.upcase
  end

  def active_for_authentication?
    super && active?
  end

  def inactive_message
    active? ? super : :inactive_account
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase if email.present?
  end

  def assign_employee_number
    return if employee_number.present?

    next_id = self.class.maximum(:id).to_i + 1

    loop do
      candidate = format("EMP-%04d", next_id)
      break self.employee_number = candidate unless self.class.exists?(employee_number: candidate)

      next_id += 1
    end
  end
end
