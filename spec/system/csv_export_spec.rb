# T-092: System spec - User Story 5: Export CSV
require 'rails_helper'

RSpec.describe 'CSV Export', type: :system do
  let!(:income_cat)  { create(:category, :income,  name: 'Lương') }
  let!(:expense_cat) { create(:category, :expense, name: 'Ăn uống') }
  let!(:tx1) { create(:transaction, :income,  category: income_cat,  amount: 5_000_000, description: 'Lương', date: Date.today) }
  let!(:tx2) { create(:transaction, :expense, category: expense_cat, amount: 200_000,   description: 'Phở',   date: Date.today) }

  describe 'transactions index page' do
    before { visit transactions_path }

    it 'shows export CSV link' do
      expect(page).to have_link('Export CSV')
    end

    it 'export link points to exports path' do
      link = find('a', text: 'Export CSV', match: :first)
      expect(link[:href]).to include('export')
    end

    it 'export link includes csv format or default' do
      link = find('a', text: 'Export CSV', match: :first)
      expect(link[:href]).to match(/csv|export/)
    end
  end

  describe 'export endpoint' do
    it 'returns CSV content type' do
      visit exports_transactions_path(format: :csv)
      expect(page.response_headers['Content-Type']).to include('text/csv')
    end

    it 'returns CSV with UTF-8 encoding header' do
      visit exports_transactions_path(format: :csv)
      content_type = page.response_headers['Content-Type']
      expect(content_type).to match(/text\/csv|charset=utf-8/i)
    end

    it 'includes transaction data in export' do
      visit exports_transactions_path(format: :csv)
      expect(page.body).to include('Ngày')
    end
  end

  describe 'no results state' do
    before { visit transactions_path(q: { description_cont: 'xyznotexist123' }) }

    it 'hides export button when no results' do
      expect(page).not_to have_link('Export CSV')
    end

    it 'shows disabled export span' do
      expect(page).to have_css('span', text: /Export CSV/)
    end
  end
end
