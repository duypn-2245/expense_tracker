# Research: Expense Tracker (Rails + PostgreSQL)

**Branch**: `001-expense-tracker` | **Date**: 2026-02-27  
**Phase**: 0 — Resolving Technical Unknowns

---

## 1. Soft Delete Strategy

**Decision**: Custom `SoftDeletable` concern dùng `deleted_at` timestamp column  
**Rationale**: Đơn giản, không phụ thuộc gem ngoài (`acts_as_paranoid` hoặc `discard`). Default scope lọc bỏ deleted records. Hard delete hoàn toàn bị tắt. Lịch sử được giữ nguyên.

```ruby
# app/models/concerns/soft_deletable.rb
module SoftDeletable
  extend ActiveSupport::Concern

  included do
    default_scope { where(deleted_at: nil) }
    scope :with_deleted, -> { unscoped }
    scope :deleted, -> { unscoped.where.not(deleted_at: nil) }
  end

  def soft_delete!
    update!(deleted_at: Time.current)
  end

  def deleted?
    deleted_at.present?
  end
end
```

**Alternatives considered**:
- `acts_as_paranoid` gem — thêm dependency, cùng chức năng, không cần thiết
- `discard` gem — tương tự, thêm complexity không cần thiết
- Hard delete — bị loại vì FR-003 yêu cầu giữ lịch sử

---

## 2. Filter & Search

**Decision**: `ransack` gem + PostgreSQL `pg_trgm` extension cho full-text search  
**Rationale**: `ransack` cung cấp Ransack::Search object cho phép kết hợp nhiều điều kiện filter từ URL params một cách declarative. `pg_trgm` cho phép case-insensitive substring search hiệu quả trên trường `description`.

**Ransack predicates dùng**:
| Filter | Ransack predicate |
|--------|------------------|
| Keyword trong description | `description_cont_any` |
| Date from | `date_gteq` |
| Date to | `date_lteq` |
| Category | `category_id_in` |
| Transaction type | `transaction_type_eq` |
| Amount min | `amount_gteq` |
| Amount max | `amount_lteq` |
| Sort | `s=date+desc` / `amount+asc` etc. |

**Migration cho pg_trgm**:
```sql
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_transactions_description_trgm ON transactions USING GIN (description gin_trgm_ops);
```

**Alternatives considered**:
- `PgSearch` gem — mạnh hơn cho full-text, nhưng overkill cho single-field search; `pg_trgm` + ransack đủ dùng
- Manual `where` clauses — verbose, khó maintain khi filter phức tạp

---

## 3. Dashboard Aggregation

**Decision**: PostgreSQL `GROUP BY` qua ActiveRecord scopes + `groupdate` gem  
**Rationale**: Tính toán ở DB level tránh load toàn bộ records vào Ruby memory. `groupdate` gem giúp group theo day/week/month với timezone awareness.

**Key queries**:
```ruby
# Tổng thu/chi theo period
Transaction.where(date: period_range)
           .group(:transaction_type)
           .sum(:amount)

# Time series (30 ngày / 12 tuần / 6 tháng)
Transaction.where(date: range)
           .group_by_day(:date, range: range)   # groupdate
           .group(:transaction_type)
           .sum(:amount)

# Category breakdown
Transaction.where(date: period_range, transaction_type: 'expense')
           .joins(:category)
           .group('categories.name', 'categories.color')
           .sum(:amount)
           .sort_by { |_, v| -v }
```

**Performance**: Với 1.000 records và proper indexes trên `(date, transaction_type)`, thời gian query < 50ms — đáp ứng SC-002 (< 1s) và SC-008 (< 300ms) với margin lớn.

**Alternatives considered**:
- Materialized views — overkill ở scale 1k records
- Redis caching — không cần cho single-user app

---

## 4. CSV Export

**Decision**: Ruby stdlib `csv` với UTF-8 BOM  
**Rationale**: Không cần gem thêm. Ruby `CSV` class hỗ trợ đầy đủ. UTF-8 BOM (`\xEF\xBB\xBF`) thêm ở đầu string để Excel nhận diện encoding đúng.

```ruby
require 'csv'

bom = "\xEF\xBB\xBF"
csv_string = CSV.generate(bom, encoding: 'UTF-8') do |csv|
  csv << ['Ngày', 'Loại', 'Danh mục', 'Số tiền', 'Mô tả']
  transactions.each do |t|
    csv << [
      t.date.strftime('%d/%m/%Y'),
      t.transaction_type == 'income' ? 'Thu nhập' : 'Chi tiêu',
      t.category.name,
      t.amount.to_s,
      t.description
    ]
  end
end
```

**Filename**: `"expense_tracker_#{Date.today.strftime('%Y-%m-%d')}.csv"` — FR-022  
**Alternatives considered**: `spreadsheet` gem — overkill, chỉ cần CSV đơn giản

---

## 5. Reactive UI (Turbo vs. SPA)

**Decision**: Hotwire (Turbo Frames + Turbo Streams + Stimulus) — bundled với Rails 7  
**Rationale**: Ứng dụng single-user, không cần offline SPA. Turbo cho phép form submissions không reload trang, live filter qua Turbo Frames. Stimulus handles JS behavior (confirm dialogs, chart initialization).

**Patterns dùng**:
| Pattern | Use case |
|---------|----------|
| Turbo Frame | Form tạo/sửa giao dịch inline (không modal popup) |
| Turbo Stream | Cập nhật danh sách sau khi tạo/xóa giao dịch |
| Stimulus controller | Filter form tự động submit khi thay đổi; chart rendering |

**Alternatives considered**:
- React + Rails API — 2 project, CI/CD phức tạp, overkill
- Vue.js inertia — thêm complexity không cần thiết
- Plain jQuery — không reactive, UX kém

---

## 6. Pagination

**Decision**: `pagy` gem  
**Rationale**: Nhanh nhất trong benchmark Ruby pagination gems. Nhẹ (~50KB vs Kaminari ~1MB). API clean, tích hợp tốt với Turbo.

```ruby
# Gemfile
gem 'pagy'

# Controller
include Pagy::Backend
@pagy, @transactions = pagy(filtered_transactions, limit: 25)

# View
include Pagy::Frontend
<%== pagy_nav(@pagy) %>
```

**Alternatives considered**:
- `kaminari` — phổ biến hơn nhưng chậm hơn, heavier
- `will_paginate` — cũ, ít maintained

---

## 7. Charts

**Decision**: `chartkick` gem + `groupdate`  
**Rationale**: Server-side data preparation với `groupdate`, client-side rendering với Chart.js via chartkick ERB helpers. Tích hợp tự nhiên với Rails views, không cần custom JS.

```erb
<%# Pie chart - category breakdown %>
<%= pie_chart @category_breakdown %>

<%# Bar chart - income vs expense over time %>
<%= bar_chart @time_series %>
```

**Alternatives considered**:
- D3.js — quá phức tạp, cần nhiều custom JS
- ApexCharts (client-side only) — cần fetch API riêng, mất tính đơn giản của server-render

---

## 8. Database Indexes Strategy

**Để đảm bảo SC-002 và SC-008:**

```sql
-- Primary query patterns
CREATE INDEX idx_transactions_date ON transactions (date);
CREATE INDEX idx_transactions_category_id ON transactions (category_id);
CREATE INDEX idx_transactions_type ON transactions (transaction_type);
CREATE INDEX idx_transactions_deleted_at ON transactions (deleted_at);

-- Composite cho Dashboard queries
CREATE INDEX idx_transactions_date_type ON transactions (date, transaction_type) WHERE deleted_at IS NULL;

-- Full-text search
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_transactions_description_trgm ON transactions USING GIN (description gin_trgm_ops);

-- Unique category name per type
CREATE UNIQUE INDEX idx_categories_name_type ON categories (LOWER(name), transaction_type);
```

---

## Resolved NEEDS CLARIFICATION

Tất cả `NEEDS CLARIFICATION` từ Technical Context đã được giải quyết. Không còn điểm nào chưa xác định.
