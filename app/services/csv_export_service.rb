require 'csv'

class CsvExportService
  HEADERS = ['Ngày', 'Loại', 'Danh mục', 'Số tiền', 'Mô tả'].freeze
  BOM = "\xEF\xBB\xBF".freeze

  def self.call(transactions)
    new(transactions).call
  end

  def initialize(transactions)
    @transactions = transactions
  end

  def call
    output = BOM.dup
    output << CSV.generate(encoding: 'UTF-8') do |csv|
      csv << HEADERS
      @transactions.includes(:category).each do |t|
        csv << [
          t.date.strftime('%d/%m/%Y'),
          t.transaction_type == 'income' ? 'Thu nhập' : 'Chi tiêu',
          t.category.name,
          t.amount.to_s,
          t.description
        ]
      end
    end
    output
  end
end
