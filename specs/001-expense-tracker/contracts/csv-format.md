# CSV Export Contract: Expense Tracker

**Branch**: `001-expense-tracker` | **Date**: 2026-02-27  
**Requirements**: FR-020, FR-021, FR-022, FR-023

---

## File Format

| Attribute | Value |
|-----------|-------|
| Encoding | UTF-8 với BOM (`\xEF\xBB\xBF`) |
| Delimiter | Dấu phẩy (`,`) |
| Line ending | CRLF (`\r\n`) — chuẩn CSV RFC 4180 |
| Quote character | `"` (double quote) |
| Filename | `expense_tracker_YYYY-MM-DD.csv` (ngày export) |

---

## Columns

| # | Header (tiếng Việt) | Field nguồn | Format | Example |
|---|---------------------|-------------|--------|---------|
| 1 | `Ngày` | `transaction.date` | `DD/MM/YYYY` | `27/02/2026` |
| 2 | `Loại` | `transaction.transaction_type` | `Thu nhập` \| `Chi tiêu` | `Chi tiêu` |
| 3 | `Danh mục` | `transaction.category.name` | plain text | `Ăn uống` |
| 4 | `Số tiền` | `transaction.amount` | decimal, no separator | `150000.00` |
| 5 | `Mô tả` | `transaction.description` | plain text, nullable | `Bữa trưa` |

---

## Sample Output

```
<BOM>Ngày,Loại,Danh mục,Số tiền,Mô tả
27/02/2026,Chi tiêu,Ăn uống,150000.00,Bữa trưa
27/02/2026,Thu nhập,Lương,15000000.00,
26/02/2026,Chi tiêu,Di chuyển,50000.00,Grab đi làm
```

*(BOM ký tự `\xEF\xBB\xBF` invisible, có ở byte đầu tiên)*

---

## Behavior Rules

| Scenario | Behavior |
|----------|----------|
| Không có giao dịch (FR-023) | Nút Export disabled hoặc redirect với flash "Không có dữ liệu để xuất" |
| Filter đang áp dụng (FR-020) | Export chỉ những transactions khớp filter hiện tại |
| Không có filter (FR-020) | Export toàn bộ active transactions |
| Soft-deleted transactions | **Không** được include vào CSV |
| Description null | Cột Mô tả để trống (empty string) |
| Amount formatting | Decimal với 2 chữ số thập phân, không dấu phân cách ngàn |

---

## Excel Compatibility (SC-004)

- UTF-8 BOM bắt buộc → Excel nhận diện tiếng Việt đúng
- Không dùng semicolon (`;`) — Excel Việt Nam cũng đọc được CSV dấu phẩy khi BOM có mặt
- Ngày format `DD/MM/YYYY` — Excel Việt Nam nhận diện đúng kiểu ngày
- Số tiền không format ngàn — tránh Excel nhầm dấu phân cách

---

## Implementation Reference

```ruby
# app/services/csv_export_service.rb
class CsvExportService
  UTF8_BOM = "\xEF\xBB\xBF"
  HEADERS = ['Ngày', 'Loại', 'Danh mục', 'Số tiền', 'Mô tả'].freeze

  def self.call(transactions)
    CSV.generate(UTF8_BOM, encoding: 'UTF-8', row_sep: "\r\n") do |csv|
      csv << HEADERS
      transactions.includes(:category).each do |t|
        csv << [
          t.date.strftime('%d/%m/%Y'),
          t.transaction_type == 'income' ? 'Thu nhập' : 'Chi tiêu',
          t.category.name,
          format('%.2f', t.amount),
          t.description.to_s
        ]
      end
    end
  end
end
```

```ruby
# app/controllers/exports/transactions_controller.rb
class Exports::TransactionsController < ApplicationController
  def index
    @transactions = TransactionFilterService.call(filter_params)

    if @transactions.empty?
      redirect_to transactions_path, alert: 'Không có dữ liệu để xuất.'
      return
    end

    filename = "expense_tracker_#{Date.today.strftime('%Y-%m-%d')}.csv"
    send_data CsvExportService.call(@transactions),
              filename: filename,
              type: 'text/csv; charset=UTF-8',
              disposition: 'attachment'
  end

  private

  def filter_params
    params.permit(q: {})
  end
end
```
