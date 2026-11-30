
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




































