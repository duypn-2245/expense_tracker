# Data Model: Expense Tracker

**Branch**: `001-expense-tracker` | **Date**: 2026-02-27  
**Phase**: 1 — Design

---

## Entities & Relationships

```
Category 1 ──────< Transaction
  (has many)         (belongs to)
```

Một `Category` có nhiều `Transaction`. Một `Transaction` thuộc về đúng một `Category`.

---

## Entity: Category

**Mục đích**: Nhóm phân loại giao dịch (VD: Ăn uống, Di chuyển, Lương).

### Schema

```ruby
# db/migrate/YYYYMMDD_create_categories.rb
create_table :categories do |t|
  t.string  :name,             null: false, limit: 100
  t.string  :transaction_type, null: false               # 'income' | 'expense'
  t.string  :icon,             null: false, default: '💰'
  t.string  :color,            null: false, default: '#6B7280'  # hex color
  t.boolean :is_default,       null: false, default: false

  t.timestamps
end

add_index :categories, [:name, :transaction_type], unique: true,
          name: 'idx_categories_name_type'
```

### ActiveRecord Model

```ruby
# app/models/category.rb
class Category < ApplicationRecord
  has_many :transactions, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true, length: { maximum: 100 },
            uniqueness: { scope: :transaction_type, case_sensitive: false,
                          message: 'đã tồn tại trong cùng loại danh mục' }
  validates :transaction_type, presence: true,
            inclusion: { in: %w[income expense] }
  validates :icon, presence: true
  validates :color, presence: true,
            format: { with: /\A#[0-9A-Fa-f]{6}\z/, message: 'phải là mã hex hợp lệ (VD: #FF5733)' }

  # Scopes
  scope :income,  -> { where(transaction_type: 'income') }
  scope :expense, -> { where(transaction_type: 'expense') }
  scope :default_categories, -> { where(is_default: true) }
  scope :custom,  -> { where(is_default: false) }

  # Helpers
  def deletable?
    transactions.empty?
  end
end
```

### Seed Data (FR-006)

```ruby
# db/seeds.rb
expense_categories = [
  { name: 'Ăn uống',    icon: '🍜', color: '#F97316' },
  { name: 'Di chuyển',  icon: '🚗', color: '#3B82F6' },
  { name: 'Mua sắm',    icon: '🛒', color: '#A855F7' },
  { name: 'Giải trí',   icon: '🎬', color: '#EC4899' },
  { name: 'Sức khỏe',   icon: '💊', color: '#EF4444' },
  { name: 'Hóa đơn',    icon: '📄', color: '#64748B' },
]

income_categories = [
  { name: 'Lương',       icon: '💼', color: '#22C55E' },
  { name: 'Thưởng',      icon: '🎁', color: '#EAB308' },
]

expense_categories.each do |attrs|
  Category.find_or_create_by!(name: attrs[:name], transaction_type: 'expense') do |c|
    c.icon = attrs[:icon]; c.color = attrs[:color]; c.is_default = true
  end
end

income_categories.each do |attrs|
  Category.find_or_create_by!(name: attrs[:name], transaction_type: 'income') do |c|
    c.icon = attrs[:icon]; c.color = attrs[:color]; c.is_default = true
  end
end
```

---

## Entity: Transaction

**Mục đích**: Đại diện cho một lần giao dịch tài chính (thu hoặc chi).

### Schema

```ruby
# db/migrate/YYYYMMDD_create_transactions.rb
create_table :transactions do |t|
  t.decimal    :amount,           null: false, precision: 15, scale: 2
  t.string     :transaction_type, null: false               # 'income' | 'expense'
  t.references :category,         null: false, foreign_key: true
  t.date       :date,             null: false
  t.text       :description                                 # nullable
  t.datetime   :deleted_at                                  # soft delete, nullable

  t.timestamps
end

# Performance indexes
add_index :transactions, :date
add_index :transactions, :transaction_type
add_index :transactions, :deleted_at
add_index :transactions, [:date, :transaction_type],
          where: 'deleted_at IS NULL', name: 'idx_transactions_active_date_type'
```

### ActiveRecord Model

```ruby
# app/models/transaction.rb
class Transaction < ApplicationRecord
  include SoftDeletable

  belongs_to :category

  # Validations
  validates :amount, presence: true,
            numericality: { greater_than: 0, message: 'phải lớn hơn 0' }
  validates :transaction_type, presence: true,
            inclusion: { in: %w[income expense] }
  validates :category, presence: true
  validates :date, presence: true

  # Validate category type matches transaction type
  validate :category_type_matches

  # Scopes
  scope :income,  -> { where(transaction_type: 'income') }
  scope :expense, -> { where(transaction_type: 'expense') }
  scope :in_period, ->(range) { where(date: range) }
  scope :recent,  -> { order(date: :desc, created_at: :desc) }

  private

  def category_type_matches
    return unless category && transaction_type
    unless category.transaction_type == transaction_type
      errors.add(:category, 'không phù hợp với loại giao dịch')
    end
  end
end
```

---

## Value Object: DashboardSummary

Không phải AR model — là plain Ruby struct trả về từ `DashboardSummaryService`.

```ruby
DashboardSummary = Data.define(
  :period,              # :day | :week | :month
  :date_range,          # Range<Date>
  :total_income,        # BigDecimal
  :total_expense,       # BigDecimal
  :balance,             # BigDecimal (total_income - total_expense)
  :category_breakdown,  # Array<{category:, total:, percentage:}>
  :time_series,         # Array<{label:, income:, expense:}>
  :top_categories       # Array<{category:, total:}> (top 5 expense)
)
```

---

## Value Object: FilterState

Không persist — built từ request params.

```ruby
# Attributes (all optional):
# - keyword:          String
# - date_from:        Date
# - date_to:          Date
# - category_ids:     Array<Integer>
# - transaction_type: 'income' | 'expense' | nil (all)
# - amount_min:       BigDecimal
# - amount_max:       BigDecimal
# - sort_by:          'date' | 'amount' | 'category' (default: 'date')
# - sort_order:       'asc' | 'desc' (default: 'desc')
```

---

## State Transitions

### Transaction Lifecycle

```
[Tạo mới] → active (deleted_at: nil)
[Soft Delete] → deleted (deleted_at: timestamp)
```

Không có restore (không yêu cầu trong spec). Transactions deleted không xuất hiện trong danh sách, filter, hay CSV export.

### Category Lifecycle

```
[Seed/Create] → active
[Delete] → chỉ cho phép nếu transactions.empty? == true
```

---

## Validation Rules Summary (mapping từ Requirements)

| Rule | FR | Model | Validation |
|------|----|-------|-----------|
| Số tiền > 0 | FR-004 | Transaction | `numericality: { greater_than: 0 }` |
| Ngày hợp lệ | FR-004 | Transaction | `validates :date, presence: true` + date type casting |
| Category tồn tại | FR-004 | Transaction | `belongs_to :category` (required by default) |
| Tên category unique theo loại | FR-009 | Category | `uniqueness: { scope: :transaction_type }` |
| Không xóa category có transactions | FR-008 | Category | `has_many :transactions, dependent: :restrict_with_error` |
| Tên category không trống | FR-007 | Category | `validates :name, presence: true` |
| Số tiền lớn (edge case) | spec | Transaction | `precision: 15, scale: 2` → max 999,999,999,999.99 |
