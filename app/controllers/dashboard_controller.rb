class DashboardController < ApplicationController
  def index
    @period = (params[:period]&.to_sym || :month)
    @period = :month unless [:day, :week, :month].include?(@period)

    @summary             = DashboardSummaryService.call(period: @period, date: Date.today)
    @recent_transactions = Transaction.includes(:category).order(date: :desc, created_at: :desc).limit(5)
  end
end
