class OrderNumberGenerator
  # Generates an order number in one of two formats:
  #
  #   - Default:  ORD-YYYYMMDD-####   (date based)
  #   - Job ref:  JOB-YYYYMMDD-####   (job reference based)
  #
  # Pass prefix: "JOB" to use the job-reference format.
  def self.generate(date = Date.current, prefix: "ORD")
    date_prefix = "#{prefix}-#{date.strftime('%Y%m%d')}"

    20.times do
      candidate = "#{date_prefix}-#{SecureRandom.random_number(10_000).to_s.rjust(4, '0')}"
      return candidate unless Order.exists?(order_number: candidate)
    end

    "#{date_prefix}-#{SecureRandom.hex(3).upcase}"
  end
end
