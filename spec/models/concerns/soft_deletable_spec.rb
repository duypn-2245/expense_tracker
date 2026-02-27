require 'rails_helper'

RSpec.describe SoftDeletable, type: :model do
  let(:record) { create(:transaction) }

  describe '#soft_delete!' do
    it 'sets deleted_at to current time' do
      travel_to(Time.current) do
        record.soft_delete!
        expect(record.deleted_at).to be_within(1.second).of(Time.current)
      end
    end
  end

  describe '#deleted?' do
    it 'returns false when deleted_at is nil' do
      expect(record.deleted?).to be false
    end

    it 'returns true after soft_delete!' do
      record.soft_delete!
      expect(record.deleted?).to be true
    end
  end

  describe 'default_scope' do
    it 'excludes soft-deleted records from .all' do
      record.soft_delete!
      expect(Transaction.all).not_to include(record)
    end

    it 'includes active records in .all' do
      expect(Transaction.all).to include(record)
    end
  end

  describe '.deleted scope' do
    it 'returns only soft-deleted records' do
      active  = create(:transaction)
      deleted = create(:transaction, :soft_deleted)
      expect(Transaction.deleted).to include(deleted)
      expect(Transaction.deleted).not_to include(active)
    end
  end
end
