require 'rails_helper'

RSpec.describe 'Exports', type: :request do
  let!(:category) { create(:category, :expense) }
  let!(:transaction) { create(:transaction, category: category, description: 'Bữa trưa') }

  describe 'GET /exports/transactions.csv' do
    it 'returns 200 with CSV content-type' do
      get exports_transactions_path(format: :csv)
      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include('text/csv')
    end

    it 'includes UTF-8 BOM' do
      get exports_transactions_path(format: :csv)
      expect(response.body.bytes.first(3)).to eq([0xEF, 0xBB, 0xBF])
    end

    it 'filename follows format expense_tracker_YYYY-MM-DD.csv' do
      get exports_transactions_path(format: :csv)
      expect(response.headers['Content-Disposition']).to include("expense_tracker_#{Date.today.strftime('%Y-%m-%d')}.csv")
    end

    context 'when no transactions exist' do
      before { Transaction.all.each(&:soft_delete!) }

      it 'redirects with flash alert (FR-023)' do
        get exports_transactions_path(format: :csv)
        expect(response).to redirect_to(transactions_path)
      end
    end
  end
end
