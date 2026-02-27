require 'rails_helper'

RSpec.describe Transaction, type: :model do
  # Associations
  it { should belong_to(:category) }

  # Validations
  it { should validate_presence_of(:amount) }
  it { should validate_presence_of(:transaction_type) }
  it { should validate_inclusion_of(:transaction_type).in_array(%w[income expense]) }
  it { should validate_presence_of(:date) }

  describe 'amount validation' do
    it 'is invalid with negative amount' do
      t = build(:transaction, amount: -1)
      expect(t).not_to be_valid
    end

    it 'is invalid with zero amount' do
      t = build(:transaction, amount: 0)
      expect(t).not_to be_valid
    end

    it 'is valid with positive amount' do
      t = build(:transaction, amount: 100)
      expect(t).to be_valid
    end
  end

  describe 'soft delete' do
    let!(:transaction) { create(:transaction) }

    it 'sets deleted_at when soft_delete! is called' do
      expect { transaction.soft_delete! }.to change { transaction.deleted_at }.from(nil)
    end

    it 'excludes soft-deleted from default scope' do
      transaction.soft_delete!
      expect(Transaction.all).not_to include(transaction)
    end

    it 'can be found via unscoped' do
      transaction.soft_delete!
      expect(Transaction.unscoped).to include(transaction)
    end

    it 'can be found via deleted scope' do
      transaction.soft_delete!
      expect(Transaction.deleted).to include(transaction)
    end
  end

  describe '#sync_transaction_type_with_category' do
    it 'syncs transaction_type with category type' do
      income_category = create(:category, :income)
      t = build(:transaction, category: income_category, transaction_type: 'expense')
      t.valid?
      expect(t.transaction_type).to eq('income')
    end
  end
end
