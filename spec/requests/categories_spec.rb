require 'rails_helper'

RSpec.describe 'Categories', type: :request do
  let!(:category) { create(:category, :expense) }

  describe 'GET /categories' do
    it 'returns 200' do
      get categories_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'POST /categories' do
    context 'with valid params' do
      let(:valid_params) { { category: { name: 'Du lịch', transaction_type: 'expense', icon: '✈️', color: '#22C55E' } } }

      it 'creates a category' do
        expect {
          post categories_path, params: valid_params, headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        }.to change(Category, :count).by(1)
      end
    end

    context 'with invalid params (blank name)' do
      let(:invalid_params) { { category: { name: '', transaction_type: 'expense', icon: '✈️', color: '#22C55E' } } }

      it 'returns unprocessable_entity' do
        post categories_path, params: invalid_params, headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    it 'does not allow setting is_default via form' do
      post categories_path,
           params: { category: { name: 'Hack', transaction_type: 'expense', icon: '💀', color: '#000000', is_default: true } },
           headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
      expect(Category.find_by(name: 'Hack')&.is_default).to be_falsy
    end
  end

  describe 'DELETE /categories/:id' do
    context 'when category has no transactions' do
      it 'destroys the category' do
        expect {
          delete category_path(category), headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        }.to change(Category, :count).by(-1)
      end
    end

    context 'when category has transactions' do
      before { create(:transaction, category: category) }

      it 'refuses to delete' do
        expect {
          delete category_path(category), headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        }.not_to change(Category, :count)
      end
    end
  end
end
