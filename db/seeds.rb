# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Default categories (FR-006)
expense_categories = [
  { name: 'Ăn uống',   icon: '🍜', color: '#F97316' },
  { name: 'Di chuyển', icon: '🚗', color: '#3B82F6' },
  { name: 'Mua sắm',   icon: '🛒', color: '#A855F7' },
  { name: 'Giải trí',  icon: '🎬', color: '#EC4899' },
  { name: 'Sức khỏe',  icon: '💊', color: '#EF4444' },
  { name: 'Hóa đơn',   icon: '📄', color: '#64748B' }
]

income_categories = [
  { name: 'Lương',  icon: '💼', color: '#22C55E' },
  { name: 'Thưởng', icon: '🎁', color: '#EAB308' }
]

expense_categories.each do |attrs|
  Category.find_or_create_by!(name: attrs[:name], transaction_type: 'expense') do |c|
    c.icon       = attrs[:icon]
    c.color      = attrs[:color]
    c.is_default = true
  end
end

income_categories.each do |attrs|
  Category.find_or_create_by!(name: attrs[:name], transaction_type: 'income') do |c|
    c.icon       = attrs[:icon]
    c.color      = attrs[:color]
    c.is_default = true
  end
end

puts "Seeded #{Category.count} categories (#{Category.default_categories.count} default)"
