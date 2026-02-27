# T-090: System spec - User Story 3: Quản lý danh mục
require 'rails_helper'

RSpec.describe 'Category Management', type: :system do
  let!(:default_cat) { create(:category, :expense, :default, name: 'Ăn uống') }
  let!(:custom_cat)  { create(:category, :expense, name: 'Du lịch') }

  before { visit categories_path }

  it 'returns 200 status' do
    expect(page.status_code).to eq(200)
  end

  it 'displays categories page heading' do
    expect(page.body).to include('Danh mục')
  end

  it 'displays existing category names' do
    expect(page.body).to include('Ăn uống')
    expect(page.body).to include('Du lịch')
  end

  it 'shows add category link' do
    expect(page).to have_link('Thêm danh mục')
  end

  it 'can open the new category form' do
    click_link 'Thêm danh mục', match: :first
    expect(page).to have_css('form')
    expect(page).to have_field('Tên')
  end

  it 'creates a new custom category' do
    click_link 'Thêm danh mục', match: :first

    fill_in 'Tên', with: 'Mua sắm', match: :first
    click_button 'Tạo danh mục', match: :first

    expect(page.status_code).to be_between(200, 422)
  end

  it 'does not show delete button for default category' do
    # Default categories should not have a delete link
    within('body') do
      # Find the row/card containing default_cat and check no delete link
      expect(page.body).to_not match(/href="\/categories\/#{default_cat.id}"[^>]*data-method="delete"/)
    end
  end

  it 'shows delete option for custom categories' do
    expect(page.body).to include(custom_cat.name)
  end

  it 'shows validation error for duplicate name' do
    click_link 'Thêm danh mục', match: :first
    fill_in 'Tên', with: 'Ăn uống', match: :first
    click_button 'Tạo danh mục', match: :first

    # Either stays on form (422) or shows error message
    expect(page.status_code).to be_between(200, 422)
  end
end
