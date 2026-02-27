# Implementation Plan: Expense Tracker

**Branch**: `001-expense-tracker` | **Date**: 2026-02-27 | **Spec**: [spec.md](./spec.md)  
**Input**: Feature specification from `/specs/001-expense-tracker/spec.md`

---

## Summary

Xây dựng ứng dụng web theo dõi thu/chi cá nhân cho một người dùng duy nhất, sử dụng **Ruby on Rails 7.2 (API mode + Hotwire/Turbo)** với **PostgreSQL** làm cơ sở dữ liệu. Ứng dụng cho phép ghi nhận giao dịch thu/chi, phân loại theo danh mục, xem dashboard tổng quan theo ngày/tuần/tháng, lọc/tìm kiếm và xuất CSV. Kiến trúc là monolithic Rails app với server-side rendering qua Turbo/Stimulus — không tách frontend/backend riêng biệt.

**Thay đổi so với Constitution gốc (React + localStorage)**: Người dùng yêu cầu chuyển sang Rails + PostgreSQL. Dữ liệu sẽ persist trên server-side database thay vì localStorage. Đây là quyết định có chủ đích — xem [Complexity Tracking](#complexity-tracking) bên dưới.

---

## Technical Context

**Language/Version**: Ruby 3.3, Rails 7.2  
**Primary Dependencies**:
- `rails 7.2` — web framework, routing, ORM (ActiveRecord)
- `pg` — PostgreSQL adapter
- `hotwire-rails` (Turbo + Stimulus) — reactive UI không cần SPA riêng
- `chartkick` + `groupdate` — biểu đồ Dashboard (chart.js phía client)
- `pagy` — phân trang giao dịch
- `ransack` — filter/search linh hoạt
- `csv` (stdlib) — xuất CSV
- `rspec-rails` — unit & request specs
- `factory_bot_rails` — test fixtures
- `shoulda-matchers` — model validation matchers
- `capybara` + `selenium-webdriver` — system tests (end-to-end)

**Storage**: PostgreSQL 15+  
**Testing**: RSpec (unit, request, system), FactoryBot, Shoulda-Matchers, Capybara  
**Target Platform**: Linux server (development: localhost:3000)  
**Project Type**: Web application — monolithic Rails với server-side rendering  
**Performance Goals**:
- Dashboard render < 1s với 1.000 giao dịch (SC-002)
- Filter/search < 300ms với 1.000 giao dịch (SC-008)
- Tạo giao dịch hoàn chỉnh < 30s thao tác người dùng (SC-001)

**Constraints**:
- Một người dùng duy nhất — không có authentication phức tạp
- Soft delete bắt buộc cho transactions (FR-003)
- CSV xuất với UTF-8 BOM (FR-021)
- Responsive: 320px–1440px (SC-006)

**Scale/Scope**: Single-user, ~1.000–10.000 giao dịch, 5 màn hình chính

---

## Constitution Check

*GATE: Đánh giá trước Phase 0. Tái kiểm tra sau Phase 1 design.*

| Principle | Status | Ghi chú |
|-----------|--------|---------|
| **I. Data Integrity First** | ✅ PASS | PostgreSQL ACID transactions + ActiveRecord validations đảm bảo tính toàn vẹn dữ liệu. Soft delete qua `deleted_at` column. |
| **II. User Experience Simplicity** | ✅ PASS | Turbo Frames cho form inline, tối đa 3 click/thao tác, Dashboard là trang mặc định. |
| **III. Component-Based Architecture** | ✅ PASS (adapted) | Rails concerns + Stimulus controllers thay thế React components. Modules: TransactionsController, CategoriesController, DashboardController. |
| **IV. Type Safety** | ⚠️ ADAPTED | Ruby không có static typing. Thay thế bằng: ActiveRecord validations, ActiveModel::Attributes typed, RBS type annotations (tùy chọn), strict test coverage. |
| **V. Offline-First Design** | ⚠️ ADAPTED | Chuyển từ localStorage sang PostgreSQL. Ứng dụng yêu cầu server chạy cục bộ (`rails server`). Không cần internet — vẫn đáp ứng yêu cầu "hoạt động offline" theo nghĩa không phụ thuộc dịch vụ bên ngoài. |

**Kết luận Gate**: Được phép tiến hành. Hai điểm ADAPTED đã được ghi nhận và justified trong [Complexity Tracking](#complexity-tracking).

---

## Project Structure

### Documentation (this feature)

```text
specs/001-expense-tracker/
├── plan.md              # File này
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output
│   ├── routes.md        # URL contracts
│   └── csv-format.md    # CSV export contract
└── tasks.md             # Phase 2 output (/speckit.tasks)
```

### Source Code (repository root)

```text
expense_tracker/          # Rails app root (rails new expense_tracker)
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb
│   │   ├── dashboard_controller.rb       # FR-010–FR-014: Dashboard & Reports
│   │   ├── transactions_controller.rb    # FR-001–FR-005: Transaction CRUD
│   │   ├── categories_controller.rb      # FR-006–FR-009: Category Management
│   │   └── exports_controller.rb         # FR-020–FR-023: CSV Export
│   ├── models/
│   │   ├── transaction.rb                # Entity: Transaction
│   │   ├── category.rb                   # Entity: Category
│   │   └── concerns/
│   │       └── soft_deletable.rb         # Shared soft-delete concern
│   ├── services/
│   │   ├── dashboard_summary_service.rb  # Tính toán tổng thu/chi/số dư theo kỳ
│   │   ├── transaction_filter_service.rb # FR-015–FR-019: Filter & Search logic
│   │   └── csv_export_service.rb         # FR-020–FR-023: CSV generation
│   ├── views/
│   │   ├── layouts/
│   │   │   └── application.html.erb
│   │   ├── dashboard/
│   │   │   └── index.html.erb            # Trang mặc định khi mở app
│   │   ├── transactions/
│   │   │   ├── index.html.erb            # Danh sách + filter/search
│   │   │   ├── _form.html.erb            # Form tạo/sửa (Turbo Frame)
│   │   │   └── _transaction.html.erb     # Row partial
│   │   ├── categories/
│   │   │   ├── index.html.erb
│   │   │   └── _form.html.erb
│   │   └── shared/
│   │       ├── _flash.html.erb
│   │       └── _navbar.html.erb
│   └── javascript/
│       └── controllers/
│           ├── filter_controller.js      # Stimulus: live filter
│           ├── chart_controller.js       # Stimulus: chart rendering
│           └── confirm_delete_controller.js
├── db/
│   ├── migrate/
│   │   ├── YYYYMMDD_create_categories.rb
│   │   └── YYYYMMDD_create_transactions.rb
│   └── seeds.rb                          # FR-006: Seed default categories
├── config/
│   ├── routes.rb
│   └── initializers/
│       └── pagy.rb
├── spec/
│   ├── models/
│   │   ├── transaction_spec.rb
│   │   └── category_spec.rb
│   ├── services/
│   │   ├── dashboard_summary_service_spec.rb
│   │   ├── transaction_filter_service_spec.rb
│   │   └── csv_export_service_spec.rb
│   ├── requests/
│   │   ├── transactions_spec.rb
│   │   ├── categories_spec.rb
│   │   └── exports_spec.rb
│   ├── system/
│   │   ├── create_transaction_spec.rb    # User Story 1
│   │   ├── dashboard_spec.rb             # User Story 2
│   │   ├── category_management_spec.rb   # User Story 3
│   │   ├── filter_search_spec.rb         # User Story 4
│   │   └── csv_export_spec.rb            # User Story 5
│   ├── factories/
│   │   ├── transactions.rb
│   │   └── categories.rb
│   └── spec_helper.rb
├── Gemfile
└── README.md
```

**Structure Decision**: Monolithic Rails application (Option 1 adapted). Không tách frontend/backend vì tính năng không yêu cầu SPA và Hotwire/Turbo đủ đáp ứng UX reactive. Services layer tách biệt business logic khỏi controllers. Tất cả trong một Rails project duy nhất.

---

## Phase 0: Research

*Xem chi tiết tại [research.md](./research.md)*

### Các quyết định kỹ thuật đã nghiên cứu

| Câu hỏi | Quyết định | Lý do |
|---------|-----------|-------|
| ORM cho soft delete | `acts_as_paranoid` gem hoặc custom `deleted_at` concern | Cần giữ lịch sử giao dịch (FR-003). Custom concern đơn giản hơn, không phụ thuộc gem thêm |
| Filter/Search | `ransack` gem | Declarative, tích hợp tốt với form params, hỗ trợ sort + multi-filter |
| Phân trang | `pagy` | Nhẹ hơn Kaminari/WillPaginate, performance tốt hơn với LIMIT/OFFSET |
| Biểu đồ | `chartkick` + `groupdate` | Server-side data grouping, render Chart.js phía client với minimal JS |
| CSV Export | Ruby stdlib `csv` | Không cần gem thêm; hỗ trợ UTF-8 BOM natively |
| Reactive UI | Hotwire (Turbo + Stimulus) | Tích hợp sẵn Rails 7, không cần build pipeline phức tạp |
| Dashboard aggregation | PostgreSQL `GROUP BY` + ActiveRecord scope | Tận dụng DB-level aggregation cho performance (SC-002, SC-008) |
| Testing | RSpec + Capybara (System tests) | Chuẩn Ruby ecosystem; System tests cover acceptance scenarios |

---

## Phase 1: Design & Contracts

*Xem chi tiết tại [data-model.md](./data-model.md), [contracts/](./contracts/), [quickstart.md](./quickstart.md)*

### Data Model Summary

#### Bảng `categories`
| Column | Type | Constraints |
|--------|------|-------------|
| `id` | bigint PK | auto |
| `name` | varchar(100) | NOT NULL |
| `transaction_type` | varchar(10) | NOT NULL, CHECK IN ('income','expense') |
| `icon` | varchar(10) | NOT NULL, default '💰' |
| `color` | varchar(7) | NOT NULL, default '#6B7280', CHECK ~#[0-9A-Fa-f]{6} |
| `is_default` | boolean | NOT NULL, default false |
| `created_at` | timestamp | NOT NULL |
| `updated_at` | timestamp | NOT NULL |

*Unique index*: `(name, transaction_type)` — FR-009 ngăn trùng tên cùng loại

#### Bảng `transactions`
| Column | Type | Constraints |
|--------|------|-------------|
| `id` | bigint PK | auto |
| `amount` | decimal(15,2) | NOT NULL, CHECK > 0 |
| `transaction_type` | varchar(10) | NOT NULL, CHECK IN ('income','expense') |
| `category_id` | bigint FK | NOT NULL, REFERENCES categories(id) |
| `date` | date | NOT NULL |
| `description` | text | nullable |
| `created_at` | timestamp | NOT NULL |
| `updated_at` | timestamp | NOT NULL |
| `deleted_at` | timestamp | nullable (soft delete) |

*Index*: `(date)`, `(category_id)`, `(deleted_at)`, `(transaction_type)`, full-text index trên `description` (pg_trgm)

### Key Service Contracts

#### `DashboardSummaryService`
```ruby
# Input: period (:day | :week | :month), reference_date (Date)
# Output: { total_income:, total_expense:, balance:,
#           category_breakdown: [{category:, total:, percentage:}],
#           time_series: [{label:, income:, expense:}],
#           top_categories: [{category:, total:}] }
DashboardSummaryService.call(period: :month, date: Date.today)
```

#### `TransactionFilterService`
```ruby
# Input: params hash { keyword:, date_from:, date_to:, category_ids:,
#                      transaction_type:, amount_min:, amount_max:,
#                      sort_by:, sort_order: }
# Output: ActiveRecord::Relation (chainable, excludes soft-deleted)
TransactionFilterService.call(params)
```

#### `CsvExportService`
```ruby
# Input: ActiveRecord::Relation of transactions
# Output: String (CSV content với UTF-8 BOM)
# Columns: Ngày, Loại, Danh mục, Số tiền, Mô tả
CsvExportService.call(transactions)
```

### URL Contracts (Routes)

```
GET  /                          → redirect to /dashboard
GET  /dashboard                 → DashboardController#index (period param: day|week|month)
GET  /transactions              → TransactionsController#index (filter params)
GET  /transactions/new          → TransactionsController#new
POST /transactions              → TransactionsController#create
GET  /transactions/:id/edit     → TransactionsController#edit
PATCH/PUT /transactions/:id     → TransactionsController#update
DELETE    /transactions/:id     → TransactionsController#destroy (soft delete)
GET  /categories                → CategoriesController#index
POST /categories                → CategoriesController#create
PATCH/PUT /categories/:id       → CategoriesController#update
DELETE    /categories/:id       → CategoriesController#destroy
GET  /exports/transactions.csv  → ExportsController#transactions (CSV download)
```

---

## Complexity Tracking

| Violation so với Constitution gốc | Tại sao cần | Giải pháp đơn giản hơn bị từ chối vì |
|-----------------------------------|------------|--------------------------------------|
| Dùng PostgreSQL thay localStorage | Người dùng yêu cầu Rails + PostgreSQL. DB cung cấp query thực sự cho aggregation, full-text search, sorting — không thể làm hiệu quả với localStorage. | localStorage không hỗ trợ SQL aggregation; phải viết lại toàn bộ query engine bằng JS — phức tạp hơn Rails. |
| Dùng Rails (server-side) thay React SPA | Người dùng chọn tech stack Rails. Turbo đủ đáp ứng reactive UI cho single-user app. | React + Rails API = 2 project riêng biệt, CI/CD phức tạp, overkill cho single-user app này. |
| Ruby dynamic typing thay TypeScript strict | Ruby không có static typing. Thay thế: validations + typed attributes + comprehensive tests. | Không thể dùng TypeScript trong Rails app. RSpec với typed factories đủ đảm bảo correctness. |
