class TransactionsController < ApplicationController
  before_action :set_transaction, only: [:edit, :update, :destroy]
  before_action :set_categories,  only: [:new, :create, :edit, :update]

  # GET /transactions
  def index
    @q = Transaction.ransack(params[:q])
    @q.sorts = 'date desc' if @q.sorts.empty?
    @total_count = @q.result.count
    @pagy, @transactions = pagy(@q.result.includes(:category))
  end

  # GET /transactions/new
  def new
    @transaction = Transaction.new
  end

  # POST /transactions
  def create
    @transaction = Transaction.new(transaction_params)

    respond_to do |format|
      if @transaction.save
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.prepend('transactions_list', partial: 'transaction', locals: { transaction: @transaction }),
            turbo_stream.update('transaction_form', partial: 'form', locals: { transaction: Transaction.new, categories: @categories }),
            turbo_stream.update('transactions_count', html: "Tìm thấy #{Transaction.count} giao dịch")
          ]
        end
        format.html { redirect_to transactions_path, notice: 'Đã tạo giao dịch thành công.' }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.update('transaction_form',
            partial: 'form', locals: { transaction: @transaction, categories: @categories }),
            status: :unprocessable_entity
        end
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  # GET /transactions/:id/edit
  def edit
  end

  # PATCH/PUT /transactions/:id
  def update
    respond_to do |format|
      if @transaction.update(transaction_params)
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace("transaction_#{@transaction.id}", partial: 'transaction', locals: { transaction: @transaction }),
            turbo_stream.update('flash_messages', partial: 'shared/flash_message', locals: { type: 'notice', message: 'Đã cập nhật giao dịch.' })
          ]
        end
        format.html { redirect_to transactions_path, notice: 'Đã cập nhật giao dịch.' }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("transaction_form_#{@transaction.id}",
            partial: 'form', locals: { transaction: @transaction, categories: @categories }),
            status: :unprocessable_entity
        end
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /transactions/:id
  def destroy
    @transaction.soft_delete!

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.remove("transaction_#{@transaction.id}"),
          turbo_stream.update('flash_messages', partial: 'shared/flash_message', locals: { type: 'notice', message: 'Đã xóa giao dịch.' })
        ]
      end
      format.html { redirect_to transactions_path, notice: 'Đã xóa giao dịch.' }
    end
  end

  private

  def set_transaction
    @transaction = Transaction.find(params[:id])
  end

  def set_categories
    @categories = Category.all.order(:transaction_type, :name)
  end

  def transaction_params
    params.require(:transaction).permit(:amount, :transaction_type, :category_id, :date, :description)
  end
end
