class CategoriesController < ApplicationController
  before_action :set_category, only: [:edit, :update, :destroy]

  # GET /categories
  def index
    @income_categories  = Category.income.order(:name)
    @expense_categories = Category.expense.order(:name)
  end

  # GET /categories/new
  def new
    @category = Category.new
  end

  # POST /categories
  def create
    @category = Category.new(category_params)

    respond_to do |format|
      if @category.save
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.prepend("#{@category.transaction_type}_categories_list",
              partial: 'category', locals: { category: @category }),
            turbo_stream.update('category_form', partial: 'form', locals: { category: Category.new })
          ]
        end
        format.html { redirect_to categories_path, notice: 'Đã tạo danh mục thành công.' }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.update('category_form',
            partial: 'form', locals: { category: @category }),
            status: :unprocessable_entity
        end
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  # GET /categories/:id/edit
  def edit
  end

  # PATCH/PUT /categories/:id
  def update
    respond_to do |format|
      if @category.update(category_params)
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("category_#{@category.id}",
            partial: 'category', locals: { category: @category })
        end
        format.html { redirect_to categories_path, notice: 'Đã cập nhật danh mục.' }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("category_form_#{@category.id}",
            partial: 'form', locals: { category: @category }),
            status: :unprocessable_entity
        end
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /categories/:id
  def destroy
    respond_to do |format|
      if @category.deletable?
        @category.destroy
        format.turbo_stream do
          render turbo_stream: turbo_stream.remove("category_#{@category.id}")
        end
        format.html { redirect_to categories_path, notice: 'Đã xóa danh mục.' }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.update('flash_messages',
            partial: 'shared/flash_message',
            locals: { type: 'alert', message: 'Không thể xóa danh mục đang có giao dịch.' })
        end
        format.html { redirect_to categories_path, alert: 'Không thể xóa danh mục đang có giao dịch.' }
      end
    end
  end

  private

  def set_category
    @category = Category.find(params[:id])
  end

  def category_params
    # is_default is NOT permitted (T-037 security)
    params.require(:category).permit(:name, :transaction_type, :icon, :color)
  end
end
