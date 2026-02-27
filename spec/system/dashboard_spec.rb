# T-089: System spec - User Story 2: Xem tổng quan dashboard
require 'rails_helper'

RSpec.describe 'Dashboard', type: :system do
  let!(:income_cat)  { create(:category, :income,  name: 'Lương') }
  let!(:expense_cat) { create(:category, :expense, name: 'Ăn uống') }

  context 'with transactions' do
    before do
      create(:transaction, :income,  category: income_cat,  amount: 10_000_000, date: Date.today)
      create(:transaction, :expense, category: expense_cat, amount: 3_000_000,  date: Date.today)
      visit dashboard_path
    end

    it 'returns 200 status' do
      expect(page.status_code).to eq(200)
    end

    it 'displays income label' do
      expect(page.body).to include('Thu nhập')
    end

    it 'displays expense label' do
      expect(page.body).to include('Chi tiêu')
    end

    it 'shows period selector buttons' do
      expect(page).to have_link('Ngày')
      expect(page).to have_link('Tuần')
      expect(page).to have_link('Tháng')
    end

    it 'shows recent transactions section' do
      expect(page.body).to include('Giao dịch gần đây')
    end

    it 'renders charts section' do
      expect(page.body).to include('chart')
    end
  end

  context 'with no transactions' do
    before { visit dashboard_path }

    it 'returns 200 status' do
      expect(page.status_code).to eq(200)
    end

    it 'shows zero balance' do
      expect(page.body).to match(/0|Chưa có/)
    end
  end
end
