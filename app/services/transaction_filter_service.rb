class TransactionFilterService
  def self.call(params)
    new(params).call
  end

  def initialize(params)
    @params = params
  end

  def call
    q = Transaction.ransack(@params[:q])
    q.sorts = 'date desc' if q.sorts.empty?
    q.result.includes(:category)
  end
end
