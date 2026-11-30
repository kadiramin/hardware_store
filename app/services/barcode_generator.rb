
class BarcodeGenerator
  PREFIX = "20"
  RANDOM_DIGITS = 10

  def self.generate
    loop do
      random_number = SecureRandom.random_number(10**RANDOM_DIGITS)
      code = "#{PREFIX}#{random_number.to_s.rjust(RANDOM_DIGITS, "0")}"

      return code unless Barcode.exists?(code: code)
    end
  end
end

