require 'rails_helper'

RSpec.describe Category, type: :model do
  # Associations
  it { should have_many(:transactions).dependent(:restrict_with_error) }

  # Validations
  it { should validate_presence_of(:name) }
  it { should validate_length_of(:name).is_at_most(100) }
  it { should validate_presence_of(:transaction_type) }
  it { should validate_inclusion_of(:transaction_type).in_array(%w[income expense]) }
  it { should validate_presence_of(:icon) }
  it { should validate_presence_of(:color) }
  it { should allow_value('#FF5733').for(:color) }
  it { should allow_value('#6B7280').for(:color) }
  it { should_not allow_value('red').for(:color) }
  it { should_not allow_value('#GGGGGG').for(:color) }

  describe 'uniqueness validation' do
    let!(:existing) { create(:category, name: 'Ăn uống', transaction_type: 'expense') }

    it 'prevents duplicate name within same transaction_type' do
      duplicate = build(:category, name: 'Ăn uống', transaction_type: 'expense')
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to be_present
    end

    it 'allows same name across different transaction_types' do
      different_type = build(:category, name: 'Ăn uống', transaction_type: 'income')
      expect(different_type).to be_valid
    end
  end

  describe '#deletable?' do
    let(:category) { create(:category) }

    it 'returns true when no transactions' do
      expect(category.deletable?).to be true
    end

    it 'returns false when has transactions' do
      create(:transaction, category: category)
      expect(category.deletable?).to be false
    end
  end

  describe 'scopes' do
    let!(:income_cat)  { create(:category, :income) }
    let!(:expense_cat) { create(:category, :expense) }
    let!(:default_cat) { create(:category, :default) }

    it '.income returns income categories' do
      expect(Category.income).to include(income_cat)
      expect(Category.income).not_to include(expense_cat)
    end

    it '.expense returns expense categories' do
      expect(Category.expense).to include(expense_cat)
      expect(Category.expense).not_to include(income_cat)
    end

    it '.default_categories returns default ones' do
      expect(Category.default_categories).to include(default_cat)
    end

    it '.custom returns non-default ones' do
      non_default = create(:category, is_default: false)
      expect(Category.custom).to include(non_default)
      expect(Category.custom).not_to include(default_cat)
    end
  end
end
