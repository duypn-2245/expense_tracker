require 'rails_helper'

RSpec.describe DashboardSummaryService, type: :service do
  let(:today) { Date.today }

  describe '.call' do
    let!(:income_cat)  { create(:category, :income) }
    let!(:expense_cat) { create(:category, :expense) }

    let!(:income_tx)  { create(:transaction, :income, category: income_cat, amount: 5_000_000, date: today) }
    let!(:expense_tx) { create(:transaction, category: expense_cat, amount: 1_500_000, date: today) }

    context 'period: :month' do
      subject { DashboardSummaryService.call(period: :month, date: today) }

      it 'returns correct total_income' do
        expect(subject[:total_income]).to eq(5_000_000)
      end

      it 'returns correct total_expense' do
        expect(subject[:total_expense]).to eq(1_500_000)
      end

      it 'returns correct balance' do
        expect(subject[:balance]).to eq(3_500_000)
      end
    end

    context 'period: :day filters only today' do
      let!(:other_day_tx) { create(:transaction, category: expense_cat, amount: 999, date: today - 1.day) }

      subject { DashboardSummaryService.call(period: :day, date: today) }

      it 'excludes transactions from other days' do
        expect(subject[:total_expense]).to eq(1_500_000)
      end
    end

    context 'period: :week filters only current week' do
      let!(:last_week_tx) { create(:transaction, category: expense_cat, amount: 999, date: today - 2.weeks) }

      subject { DashboardSummaryService.call(period: :week, date: today) }

      it 'excludes transactions from other weeks' do
        expect(subject[:total_expense]).to eq(1_500_000)
      end
    end

    context 'empty period' do
      subject { DashboardSummaryService.call(period: :day, date: today - 100.days) }

      it 'returns zero values' do
        expect(subject[:total_income]).to eq(0)
        expect(subject[:total_expense]).to eq(0)
        expect(subject[:balance]).to eq(0)
      end

      it 'returns empty category_breakdown' do
        expect(subject[:category_breakdown]).to eq([])
      end
    end

    context 'category_breakdown' do
      subject { DashboardSummaryService.call(period: :month, date: today) }

      it 'calculates correct percentage' do
        breakdown = subject[:category_breakdown]
        expect(breakdown.first[:percentage]).to eq(100.0)
      end
    end

    context 'top_categories' do
      subject { DashboardSummaryService.call(period: :month, date: today) }

      it 'limits to 5 entries' do
        expect(subject[:top_categories].size).to be <= 5
      end

      it 'sorts by total desc' do
        totals = subject[:top_categories].map { |t| t[:total] }
        expect(totals).to eq(totals.sort.reverse)
      end
    end
  end
end
