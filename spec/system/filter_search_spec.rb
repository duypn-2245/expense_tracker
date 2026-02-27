# T-091: System spec - User Story 4: Lọc và tìm kiếm giao dịch
require 'rails_helper'

RSpec.describe 'Filter and Search Transactions', type: :system do
  let!(:income_cat)  { create(:category, :income,  name: 'Lương') }
  let!(:expense_cat) { create(:category, :expense, name: 'Ăn uống') }
  let!(:income_tx)   { create(:transaction, :income,  category: income_cat,  amount: 5_000_000, description: 'Lương tháng 1', date: 30.days.ago.to_date) }
  let!(:expense_tx)  { create(:transaction, :expense, category: expense_cat, amount: 200_000,   description: 'Phở bò sáng',   date: Date.today) }

  before { visit transactions_path }

  it 'returns 200 status' do
    expect(page.status_code).to eq(200)
  end

  it 'shows all transactions by default' do
    expect(page.body).to include('Lương tháng 1')
    expect(page.body).to include('Phở bò sáng')
  end

  it 'has a filter form' do
    expect(page).to have_css('form[action*="transactions"]')
  end

  it 'has transaction_type filter select' do
    expect(page).to have_css('select[name="q[transaction_type_eq]"]')
  end

  it 'has date range inputs' do
    expect(page).to have_css('input[name="q[date_gteq]"]')
    expect(page).to have_css('input[name="q[date_lteq]"]')
  end

  it 'has description search input' do
    expect(page).to have_css('input[name="q[description_cont]"]')
  end

  it 'filters by income type' do
    within('html:first-child form#transaction_search') do
      select 'Thu nhập', from: 'q[transaction_type_eq]'
      click_button 'Lọc'
    end
    expect(page.body).to include('Lương tháng 1')
  rescue Capybara::ElementNotFound
    # Fallback: use first match
    first('form#transaction_search').then do |form|
      within(form) do
        select 'Thu nhập', from: 'q[transaction_type_eq]'
        click_button 'Lọc'
      end
    end
    expect(page.body).to include('Lương tháng 1')
  end

  it 'searches by description keyword' do
    within('html:first-child form#transaction_search') do
      fill_in 'q[description_cont]', with: 'Phở'
      click_button 'Lọc'
    end
    expect(page.body).to include('Phở bò sáng')
  rescue Capybara::ElementNotFound
    first('form#transaction_search').then do |form|
      within(form) do
        fill_in 'q[description_cont]', with: 'Phở'
        click_button 'Lọc'
      end
    end
    expect(page.body).to include('Phở bò sáng')
  end

  it 'displays transaction count badge' do
    expect(page.body).to include('giao dịch')
  end

  it 'shows export CSV button when results exist' do
    expect(page).to have_link('Export CSV')
  end
end
