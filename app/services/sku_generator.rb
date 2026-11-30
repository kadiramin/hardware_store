
class SkuGenerator
  def self.generate
    loop do
      sku = "HW-#{SecureRandom.hex(5).upcase}"

      return sku unless Product.exists?(sku: sku)
    end
  end
end

