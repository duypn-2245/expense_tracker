class DashboardSummaryService
  def self.call(period:, date: Date.today)
    new(period: period, date: date).call
  end

  def initialize(period:, date:)
    @period = period
    @date   = date
  end

  def call
    {
      period:             @period,
      date_range:         date_range,
      total_income:       total_income,
      total_expense:      total_expense,
      balance:            total_income - total_expense,
      category_breakdown: category_breakdown,
      time_series:        time_series,
      top_categories:     top_categories
    }
  end

  private

  def date_range
    case @period
    when :day
      @date..@date
    when :week
      @date.beginning_of_week..@date.end_of_week
    when :month
      @date.beginning_of_month..@date.end_of_month
    end
  end

  def base_scope
    Transaction.in_period(date_range)
  end

  def total_income
    base_scope.income.sum(:amount)
  end

  def total_expense
    base_scope.expense.sum(:amount)
  end

  def category_breakdown
    expense_total = total_expense
    return [] if expense_total.zero?

    base_scope
      .expense
      .joins(:category)
      .group('categories.id', 'categories.name', 'categories.icon', 'categories.color')
      .sum(:amount)
      .map do |(id, name, icon, color), total|
        {
          category: { id: id, name: name, icon: icon, color: color },
          total:     total,
          percentage: (total / expense_total * 100).round(1)
        }
      end
      .sort_by { |item| -item[:total] }
  end

  def time_series
    case @period
    when :day
      # Last 30 days
      range = (30.days.ago.to_date)..@date
      transactions = Transaction.in_period(range).group_by_day(:date, range: range)
      build_time_series(transactions)
    when :week
      # Last 12 weeks
      range = (12.weeks.ago.to_date.beginning_of_week)..@date.end_of_week
      transactions = Transaction.in_period(range).group_by_week(:date, range: range)
      build_time_series(transactions)
    when :month
      # Last 6 months
      range = (6.months.ago.to_date.beginning_of_month)..@date.end_of_month
      transactions = Transaction.in_period(range).group_by_month(:date, range: range)
      build_time_series(transactions)
    end
  end

  def build_time_series(grouped_transactions)
    income_data  = grouped_transactions.income.sum(:amount)
    expense_data = grouped_transactions.expense.sum(:amount)

    income_data.keys.map do |label|
      {
        label:   label,
        income:  income_data[label]  || 0,
        expense: expense_data[label] || 0
      }
    end
  end

  def top_categories
    base_scope
      .expense
      .joins(:category)
      .group('categories.id', 'categories.name', 'categories.icon', 'categories.color')
      .sum(:amount)
      .sort_by { |_, total| -total }
      .first(5)
      .map do |(id, name, icon, color), total|
        {
          category: { id: id, name: name, icon: icon, color: color },
          total:     total
        }
      end
  end
end
