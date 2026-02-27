require 'rails_helper'

RSpec.describe TransactionFilterService, type: :service do
  let!(:income_cat)  { create(:category, :income) }
  let!(:expense_cat) { create(:category, :expense) }

  let!(:t1) { create(:transaction, :income, category: income_cat, amount: 5_000_000, date: Date.today, description: 'Lương tháng 2') }
  let!(:t2) { create(:transaction, category: expense_cat, amount: 150_000, date: Date.today - 5.days, description: 'Bữa trưa') }
  let!(:t3) { create(:transaction, category: expense_cat, amount: 500_000, date: Date.today - 10.days, description: 'Mua sắm') }
  let!(:deleted) { create(:transaction, :soft_deleted, category: expense_cat) }

  def call(q = {})
    TransactionFilterService.call({ q: q })
  end

  it 'does not return soft-deleted records' do
    expect(call).not_to include(deleted)
  end

  it 'filters by transaction_type_eq' do
    result = call(transaction_type_eq: 'income')
    expect(result).to include(t1)
    expect(result).not_to include(t2)
  end

  it 'filters by date_gteq' do
    result = call(date_gteq: Date.today - 6.days)
    expect(result).to include(t1, t2)
    expect(result).not_to include(t3)
  end

  it 'filters by date_lteq' do
    result = call(date_lteq: Date.today - 5.days)
    expect(result).to include(t2, t3)
    expect(result).not_to include(t1)
  end

  it 'searches description_cont case-insensitively' do
    result = call(description_cont: 'bữa trưa')
    expect(result).to include(t2)
    expect(result).not_to include(t1)
  end

  it 'filters by category_id_in' do
    result = call(category_id_in: [income_cat.id])
    expect(result).to include(t1)
    expect(result).not_to include(t2)
  end

  it 'defaults to date desc sort' do
    result = call
    expect(result.first).to eq(t1)
  end
end
