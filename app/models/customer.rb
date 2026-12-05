class Customer < ApplicationRecord
  ID_TYPES = {
    "national_id" => "National ID",
    "passport" => "Passport",
    "driver_license" => "Driver License",
    "residence_card" => "Residence Card",
    "other" => "Other"
  }.freeze

  has_one_attached :id_photo

  has_many :orders, dependent: :restrict_with_error

  before_validation :assign_customer_number, on: :create

  validates :customer_number, presence: true, uniqueness: true
  validates :full_name, presence: true, length: { maximum: 160 }
  validates :phone, presence: true, length: { maximum: 40 }
  validates :phone_alt, length: { maximum: 40 }, allow_blank: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :id_type, inclusion: { in: ID_TYPES.keys }
  validates :id_number, uniqueness: { case_sensitive: false }, allow_blank: true
  validates :credit_limit,
            numericality: { greater_than_or_equal_to: 0 }
  validates :opening_balance,
            numericality: { greater_than_or_equal_to: 0 }

  validate :id_photo_must_be_a_valid_image

  scope :active, -> { where(active: true) }
  scope :search, lambda { |query|
    next all if query.blank?

    pattern = "%#{sanitize_sql_like(query.to_s.strip)}%"

    where(
      <<~SQL.squish,
        customers.full_name ILIKE :q OR
        customers.full_name_ar ILIKE :q OR
        customers.customer_number ILIKE :q OR
        customers.phone ILIKE :q OR
        customers.phone_alt ILIKE :q OR
        customers.email ILIKE :q OR
        customers.id_number ILIKE :q
      SQL
      q: pattern
    )
  }

  def name_for(locale = I18n.locale)
    if locale.to_s == "ar" && full_name_ar.present?
      full_name_ar
    else
      full_name
    end
  end

  def id_type_label
    I18n.t("id_types.#{id_type}", default: ID_TYPES[id_type] || id_type)
  end

  def contact_summary
    [ phone, email ].compact_blank.join(" · ")
  end

  def address_summary
    [ district, city, governorate ].compact_blank.join(", ")
  end

  def orders_total
    orders.where.not(status: "cancelled").sum(:total)
  end

  def outstanding_balance
    credit_balance = orders
                     .where(payment_type: "credit")
                     .where.not(status: "cancelled")
                     .sum(:balance_due)

    opening_balance.to_d + credit_balance
  end

  def available_credit
    [ credit_limit.to_d - outstanding_balance, 0 ].max
  end

  def initials
    full_name.to_s.split.first(2).map { |part| part[0] }.join.upcase
  end

  private

  def assign_customer_number
    return if customer_number.present?

    next_id = self.class.maximum(:id).to_i + 1

    loop do
      candidate = format("CUS-%05d", next_id)
      break self.customer_number = candidate unless self.class.exists?(customer_number: candidate)

      next_id += 1
    end
  end

  def id_photo_must_be_a_valid_image
    return unless id_photo.attached?

    unless id_photo.blob.content_type.in?(%w[image/jpeg image/png image/webp image/gif])
      errors.add(:id_photo, "must be a JPEG, PNG, WEBP or GIF image")
    end

    return unless id_photo.blob.byte_size > 8.megabytes

    errors.add(:id_photo, "must be smaller than 8 MB")
  end
end
