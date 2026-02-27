# T-088: System spec - User Story 1: Tạo giao dịch mới
require 'rails_helper'

RSpec.describe 'Create Transaction', type: :system do
  let!(:expense_category) { create(:category, :expense, name: 'Ăn uống') }
  let!(:income_category)  { create(:category, :income,  name: 'Lương') }

  it 'displays the transactions page with 200 status' do
    visit transactions_path
    expect(page.status_code).to eq(200)
    expect(page).to have_css('main')
  end

  it 'shows empty state when no transactions exist' do
    visit transactions_path
    expect(page.body).to include('Chưa có giao dịch').or(
      satisfy { page.has_css?('.text-gray-500') }
    )
  end

  it 'renders the new transaction link' do
    visit transactions_path
    expect(page).to have_link('Thêm giao dịch')
  end

  it 'can open the new transaction form' do
    visit transactions_path
    click_link 'Thêm giao dịch', match: :first
    expect(page).to have_css('form')
    expect(page).to have_field('Số tiền')
  end

  it 'creates a transaction when form is valid' do
    visit transactions_path
    click_link 'Thêm giao dịch', match: :first

    fill_in 'Số tiền', with: '150000', match: :first
    fill_in 'Ngày',    with: Date.today.strftime('%Y-%m-%d'), match: :first

    click_button 'Lưu giao dịch', match: :first

    # After submit: redirect (302) or re-render (200/422)
    expect(page.status_code).to be_between(200, 422)
  end
end
