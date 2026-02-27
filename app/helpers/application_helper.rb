module ApplicationHelper
  include Pagy::Frontend

  # Format amount as VNĐ currency (T-045)
  # Example: format_currency(1_500_000) => "1.500.000 ₫"
  def format_currency(amount)
    number_to_currency(amount, unit: '₫', separator: ',', delimiter: '.', format: '%n %u', precision: 0)
  end
end
