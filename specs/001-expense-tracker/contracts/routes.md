# Routes Contract: Expense Tracker

**Branch**: `001-expense-tracker` | **Date**: 2026-02-27

---

## Rails Routes

```ruby
# config/routes.rb
Rails.application.routes.draw do
  root 'dashboard#index'

  # Dashboard (FR-010–FR-014)
  get 'dashboard', to: 'dashboard#index', as: :dashboard

  # Transactions (FR-001–FR-005, FR-015–FR-019)
  resources :transactions, except: [:show]

  # Categories (FR-006–FR-009)
  resources :categories, except: [:show]

  # CSV Export (FR-020–FR-023)
  namespace :exports do
    get 'transactions', to: 'transactions#index', defaults: { format: :csv }
  end
end
```

---

## URL Reference

| Method | Path | Controller#Action | Description |
|--------|------|------------------|-------------|
| GET | `/` | `dashboard#index` | Redirect to dashboard |
| GET | `/dashboard` | `dashboard#index` | Dashboard tổng quan |
| GET | `/transactions` | `transactions#index` | Danh sách + filter |
| GET | `/transactions/new` | `transactions#new` | Form tạo mới (Turbo Frame) |
| POST | `/transactions` | `transactions#create` | Lưu giao dịch mới |
| GET | `/transactions/:id/edit` | `transactions#edit` | Form chỉnh sửa (Turbo Frame) |
| PATCH/PUT | `/transactions/:id` | `transactions#update` | Cập nhật giao dịch |
| DELETE | `/transactions/:id` | `transactions#destroy` | Soft delete |
| GET | `/categories` | `categories#index` | Danh sách danh mục |
| GET | `/categories/new` | `categories#new` | Form tạo danh mục |
| POST | `/categories` | `categories#create` | Lưu danh mục mới |
| GET | `/categories/:id/edit` | `categories#edit` | Form chỉnh sửa |
| PATCH/PUT | `/categories/:id` | `categories#update` | Cập nhật danh mục |
| DELETE | `/categories/:id` | `categories#destroy` | Xóa danh mục (nếu không có transactions) |
| GET | `/exports/transactions.csv` | `exports/transactions#index` | Download CSV |

---

## Query Parameters

### GET `/dashboard`

| Param | Type | Values | Default | Description |
|-------|------|--------|---------|-------------|
| `period` | string | `day`, `week`, `month` | `month` | Kỳ thống kê |

**Example**: `GET /dashboard?period=week`

---

### GET `/transactions`

| Param | Type | Values | Default | Description |
|-------|------|--------|---------|-------------|
| `q[description_cont]` | string | any | — | Keyword search (ransack) |
| `q[date_gteq]` | date | YYYY-MM-DD | — | Ngày từ |
| `q[date_lteq]` | date | YYYY-MM-DD | — | Ngày đến |
| `q[category_id_in][]` | integer[] | category IDs | — | Lọc theo danh mục |
| `q[transaction_type_eq]` | string | `income`, `expense` | — | Lọc theo loại |
| `q[amount_gteq]` | decimal | > 0 | — | Số tiền từ |
| `q[amount_lteq]` | decimal | > 0 | — | Số tiền đến |
| `q[s]` | string | `date+desc`, `amount+asc`, `category_name+asc` | `date+desc` | Sắp xếp |
| `page` | integer | ≥ 1 | 1 | Trang hiện tại (pagy) |

**Example**: `GET /transactions?q[transaction_type_eq]=expense&q[date_gteq]=2026-02-01&q[s]=amount+desc`

---

### GET `/exports/transactions.csv`

Nhận cùng params `q[...]` như `/transactions` — export theo filter hiện tại.

**Response Headers**:
```
Content-Type: text/csv; charset=UTF-8
Content-Disposition: attachment; filename="expense_tracker_2026-02-27.csv"
```

---

## Response Formats

### Turbo Stream (sau create/update/destroy)

```
Content-Type: text/vnd.turbo-stream.html
```

Turbo Streams cập nhật DOM inline:
- `create` thành công → prepend transaction row vào list, reset form
- `create` thất bại → replace form với validation errors
- `destroy` → remove transaction row khỏi list
- `create category` thành công → append vào list, reset form

### Redirect (fallback non-Turbo)

- `create` thành công → redirect to `/transactions`
- `destroy` → redirect to `/transactions`

---

## HTTP Status Codes

| Scenario | Status |
|----------|--------|
| Render page thành công | 200 OK |
| Create/Update thành công (Turbo) | 200 OK (Turbo Stream) |
| Create/Update thành công (HTML) | 302 Redirect |
| Validation error | 422 Unprocessable Entity |
| Record not found | 404 Not Found |
| Delete category có transactions | 422 + flash error |
| CSV export không có data | 204 No Content hoặc redirect với flash |
