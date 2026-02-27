require 'rails_helper'
require 'csv'

RSpec.describe CsvExportService, type: :service do
  let!(:expense_cat) { create(:category, :expense, name: 'Ăn uống', icon: '🍜', color: '#F97316') }
  let!(:income_cat)  { create(:category, :income,  name: 'Lương',   icon: '💼', color: '#22C55E') }

  let!(:tx1) { create(:transaction, category: expense_cat, amount: 150_000, date: Date.new(2026, 2, 27), description: 'Bữa trưa') }
  let!(:tx2) { create(:transaction, :income, category: income_cat, amount: 5_000_000, date: Date.new(2026, 2, 1), description: 'Lương tháng 2') }

  subject(:csv_string) { CsvExportService.call(Transaction.all) }

  it 'starts with UTF-8 BOM' do
    expect(csv_string.bytes.first(3)).to eq([0xEF, 0xBB, 0xBF])
  end

  it 'includes correct header row' do
    rows = CSV.parse(csv_string.sub("\xEF\xBB\xBF", ''), encoding: 'UTF-8')
    expect(rows.first).to eq(['Ngày', 'Loại', 'Danh mục', 'Số tiền', 'Mô tả'])
  end

  it 'includes correct data rows' do
    rows = CSV.parse(csv_string.sub("\xEF\xBB\xBF", ''), encoding: 'UTF-8')
    dates = rows[1..].map(&:first)
    expect(dates).to include('27/02/2026', '01/02/2026')
  end

  it 'formats type as Vietnamese' do
    rows = CSV.parse(csv_string.sub("\xEF\xBB\xBF", ''), encoding: 'UTF-8')
    types = rows[1..].map { |r| r[1] }
    expect(types).to include('Chi tiêu', 'Thu nhập')
  end

  it 'includes category name' do
    rows = CSV.parse(csv_string.sub("\xEF\xBB\xBF", ''), encoding: 'UTF-8')
    categories = rows[1..].map { |r| r[2] }
    expect(categories).to include('Ăn uống', 'Lương')
  end

  it 'returns only header for empty collection' do
    rows = CSV.parse(CsvExportService.call(Transaction.none).sub("\xEF\xBB\xBF", ''), encoding: 'UTF-8')
    expect(rows.size).to eq(1)
  end

  it 'encodes Vietnamese characters correctly in UTF-8' do
    expect(csv_string.encoding.name).to eq('UTF-8')
    expect(csv_string).to include('Bữa trưa')
  end
end
