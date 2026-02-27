require 'rails_helper'

RSpec.describe 'Transactions', type: :request do
  let!(:category) { create(:category, :expense) }
  let!(:transaction) { create(:transaction, category: category) }

  describe 'GET /transactions' do
    it 'returns 200' do
      get transactions_path
      expect(response).to have_http_status(:ok)
    end

    it 'filters by transaction_type_eq' do
      get transactions_path, params: { q: { transaction_type_eq: 'expense' } }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(transaction.description.to_s)
    end
  end

  describe 'POST /transactions' do
    context 'with valid params' do
      let(:valid_params) do
        { transaction: { amount: 100_000, category_id: category.id, date: Date.today, description: 'Test' } }
      end

      it 'creates a transaction and returns turbo_stream' do
        expect {
          post transactions_path, params: valid_params, headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        }.to change(Transaction, :count).by(1)
        expect(response).to have_http_status(:ok)
      end
    end

    context 'with invalid params' do
      let(:invalid_params) { { transaction: { amount: -1, category_id: category.id, date: Date.today } } }

      it 'returns unprocessable_entity' do
        post transactions_path, params: invalid_params, headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'PATCH /transactions/:id' do
    context 'with valid params' do
      it 'updates the transaction' do
        patch transaction_path(transaction),
              params: { transaction: { amount: 200_000 } },
              headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        expect(transaction.reload.amount).to eq(200_000)
      end
    end
  end

  describe 'DELETE /transactions/:id' do
    it 'soft deletes the transaction' do
      delete transaction_path(transaction), headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
      expect(transaction.reload.deleted_at).not_to be_nil
      expect(response).to have_http_status(:ok)
    end

    it 'returns 404 for non-existent transaction' do
      delete transaction_path(id: 99999)
      expect(response).to have_http_status(:not_found)
    end
  end
end
