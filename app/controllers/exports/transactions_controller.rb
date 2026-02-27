module Exports
  class TransactionsController < ApplicationController
    def index
      @transactions = TransactionFilterService.call(params)

      if @transactions.none?
        redirect_to transactions_path, alert: 'Không có dữ liệu để xuất.'
        return
      end

      filename = "expense_tracker_#{Date.today.strftime('%Y-%m-%d')}.csv"
      send_data CsvExportService.call(@transactions),
                filename:    filename,
                type:        'text/csv; charset=utf-8',
                disposition: 'attachment'
    end
  end
end
