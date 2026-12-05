
# ==========================================
# HARDWARE STORE INITIAL DATA
# English / Arabic
# ==========================================

ActiveRecord::Base.transaction do
  # ----------------------------------------
  # CATEGORIES
  # ----------------------------------------

  categories = [
    {
      code: "TOOLS",
      en: "Tools",
      ar: "العدد"
    },
    {
      code: "ELECTRICAL",
      en: "Electrical",
      ar: "كهربائيات"
    },
    {
      code: "PLUMBING",
      en: "Plumbing",
      ar: "السباكة"
    },
    {
      code: "PAINT",
      en: "Paint",
      ar: "الدهانات"
    },
    {
      code: "FASTENERS",
      en: "Fasteners",
      ar: "المثبتات"
    },
    {
      code: "BUILDING",
      en: "Building Materials",
      ar: "مواد البناء"
    }
  ]

  categories.each_with_index do |data, index|
    category = Category.find_or_initialize_by(code: data[:code])

    category.active = true
    category.position = index + 1
    category.save!

    {
      "en" => data[:en],
      "ar" => data[:ar]
    }.each do |locale, name|
      category.category_translations.find_or_create_by!(
        locale: locale
      ) do |translation|
        translation.name = name
      end
    end
  end

  # ----------------------------------------
  # UNITS
  # ----------------------------------------

  units = [
    {
      code: "PC",
      dimension: "count",
      symbol: "pc",
      decimals: 0,
      en: "Piece",
      ar: "قطعة"
    },
    {
      code: "BOX",
      dimension: "count",
      symbol: "box",
      decimals: 0,
      en: "Box",
      ar: "صندوق"
    },
    {
      code: "CTN",
      dimension: "count",
      symbol: "ctn",
      decimals: 0,
      en: "Carton",
      ar: "كرتون"
    },
    {
      code: "M",
      dimension: "length",
      symbol: "m",
      decimals: 3,
      en: "Metre",
      ar: "متر"
    },
    {
      code: "KG",
      dimension: "mass",
      symbol: "kg",
      decimals: 3,
      en: "Kilogram",
      ar: "كيلوغرام"
    },
    {
      code: "L",
      dimension: "volume",
      symbol: "L",
      decimals: 3,
      en: "Litre",
      ar: "لتر"
    },
    {
      code: "SET",
      dimension: "count",
      symbol: "set",
      decimals: 0,
      en: "Set",
      ar: "طقم"
    }
  ]

  units.each do |data|
    unit = Unit.find_or_initialize_by(code: data[:code])

    unit.dimension = data[:dimension]
    unit.symbol = data[:symbol]
    unit.decimal_places = data[:decimals]
    unit.active = true
    unit.save!

    {
      "en" => data[:en],
      "ar" => data[:ar]
    }.each do |locale, name|
      unit.unit_translations.find_or_create_by!(
        locale: locale
      ) do |translation|
        translation.name = name
      end
    end
  end
end

puts "Initial categories and units created successfully!"

# ==========================================
# DEFAULT CURRENCIES, WAREHOUSE AND TAX RATE
# ==========================================

ActiveRecord::Base.transaction do
  currency_defaults = [
    { code: "IQD", name: "Iraqi Dinar", symbol: "IQD", decimal_places: 0, is_base: true },
    { code: "USD", name: "US Dollar", symbol: "$", decimal_places: 2, is_base: false }
  ]

  currency_defaults.each do |attributes|
    currency = Currency.find_or_initialize_by(code: attributes[:code])
    currency.assign_attributes(attributes)
    currency.active = true
    currency.save!
  end

  warehouse = Warehouse.find_or_initialize_by(code: "MAIN")
  warehouse.name = "Main Warehouse"
  warehouse.address ||= "Main store location"
  warehouse.active = true
  warehouse.save!

  tax_rate = TaxRate.find_or_initialize_by(code: "NONE")
  tax_rate.name = "No Tax"
  tax_rate.rate = 0
  tax_rate.active = true
  tax_rate.save!
end

puts "Default currencies, warehouse and tax rate are ready!"

# ==========================================
# EMPLOYEE ACCOUNTS
# ==========================================
# Credentials live in .env (git-ignored). Copy .env.example to .env and
# change the passwords before using the app anywhere but a local machine.

accounts = [
  {
    role: "admin",
    email: ENV["ADMIN_EMAIL"],
    password: ENV["ADMIN_PASSWORD"],
    full_name: ENV["ADMIN_NAME"].presence || "Store Administrator"
  },
  {
    role: "manager",
    email: ENV["MANAGER_EMAIL"],
    password: ENV["MANAGER_PASSWORD"],
    full_name: ENV["MANAGER_NAME"].presence || "Store Manager"
  },
  {
    role: "cashier",
    email: ENV["CASHIER_EMAIL"],
    password: ENV["CASHIER_PASSWORD"],
    full_name: ENV["CASHIER_NAME"].presence || "Counter Cashier"
  }
]

accounts.each do |account|
  if account[:email].blank? || account[:password].blank?
    warn "Skipping #{account[:role]} account: set its email and password in .env"
    next
  end

  user = User.find_or_initialize_by(email: account[:email].to_s.strip.downcase)
  user.full_name = account[:full_name]
  user.role = account[:role]
  user.active = true
  user.password = account[:password]
  user.password_confirmation = account[:password]
  user.save!
end

puts "Employee accounts are ready: #{User.order(:role).pluck(:email).join(', ')}"
