class OrderNumberGenerator
  def self.generate(date = Date.current)
    prefix = "ORD-#{date.strftime('%Y%m%d')}"

    20.times do
      candidate = "#{prefix}-#{SecureRandom.random_number(10_000).to_s.rjust(4, '0')}"
      return candidate unless Order.exists?(order_number: candidate)
    end

    "#{prefix}-#{SecureRandom.hex(3).upcase}"
  end
end
