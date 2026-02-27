# Feature Specification: Expense Tracker

**Feature Branch**: `001-expense-tracker`  
**Created**: 2026-02-27  
**Status**: Draft  
**Input**: User description: "Ứng dụng theo dõi thu/chi, phân loại và báo cáo chi tiêu hằng tháng. Người dùng tạo Transactions (thu/chi), gắn Category, xem Dashboard theo ngày/tuần/tháng. Hỗ trợ lọc, tìm kiếm, và export CSV đơn giản."

---

## Assumptions

- Ứng dụng chạy hoàn toàn offline, không có backend — dữ liệu lưu trên localStorage.
- Một người dùng duy nhất trên thiết bị (không có hệ thống đăng nhập/đa tài khoản).
- Đơn vị tiền tệ mặc định là VNĐ, không cần chuyển đổi ngoại tệ.
- Các category mặc định được seed sẵn; người dùng có thể tạo thêm category tùy chỉnh.
- Export CSV hỗ trợ UTF-8 BOM để tương thích với Excel.

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Ghi nhận giao dịch thu/chi (Priority: P1)

Người dùng muốn nhanh chóng ghi lại một khoản thu nhập hoặc chi tiêu, chọn danh mục, nhập số tiền, ngày và mô tả tùy chọn. Sau khi lưu, giao dịch xuất hiện ngay trong danh sách.

**Why this priority**: Đây là chức năng cốt lõi — không có giao dịch thì toàn bộ ứng dụng không có giá trị. Mọi tính năng khác đều phụ thuộc vào dữ liệu này.

**Independent Test**: Mở ứng dụng → nhấn "Thêm giao dịch" → điền form → lưu → kiểm tra giao dịch xuất hiện trong danh sách với đúng thông tin. Không cần bất kỳ tính năng nào khác.

**Acceptance Scenarios**:

1. **Given** người dùng đang trên trang danh sách giao dịch, **When** nhấn "Thêm giao dịch" và điền đầy đủ (loại = Chi tiêu, số tiền = 150.000, category = Ăn uống, ngày = hôm nay, mô tả = "Bữa trưa"), **Then** giao dịch xuất hiện đầu danh sách với đúng thông tin và tổng chi được cập nhật trên Dashboard.
2. **Given** form đang mở, **When** để trống trường "Số tiền" và nhấn Lưu, **Then** form hiển thị lỗi "Số tiền là bắt buộc" và không đóng.
3. **Given** form đang mở, **When** nhập số tiền âm (−50.000), **Then** hệ thống hiển thị lỗi "Số tiền phải lớn hơn 0".
4. **Given** giao dịch đã lưu, **When** nhấn "Sửa" và thay đổi số tiền, **Then** danh sách và Dashboard phản ánh số tiền mới ngay lập tức.
5. **Given** giao dịch đã lưu, **When** nhấn "Xóa" và xác nhận, **Then** giao dịch không còn hiển thị trong danh sách nhưng vẫn được giữ trong lịch sử (soft delete).

---

### User Story 2 — Xem Dashboard tổng quan theo kỳ (Priority: P2)

Người dùng muốn thấy ngay tổng thu, tổng chi, và số dư còn lại của một khoảng thời gian (ngày/tuần/tháng). Dashboard phải hiển thị ngay khi mở ứng dụng.

**Why this priority**: Dashboard cung cấp cái nhìn nhanh về tình hình tài chính — giá trị cốt lõi thứ hai sau việc nhập liệu.

**Independent Test**: Tạo ít nhất 2 giao dịch (một thu, một chi) → mở Dashboard → kiểm tra tổng thu, tổng chi, số dư hiển thị đúng; chuyển giữa các chế độ Ngày / Tuần / Tháng và kiểm tra con số thay đổi theo đúng kỳ.

**Acceptance Scenarios**:

1. **Given** có các giao dịch trong tháng hiện tại, **When** mở Dashboard (chế độ mặc định: Tháng), **Then** hiển thị đúng tổng thu, tổng chi và số dư = tổng thu − tổng chi.
2. **Given** đang ở Dashboard chế độ Tháng, **When** chuyển sang chế độ Tuần, **Then** chỉ hiển thị các giao dịch trong tuần hiện tại và con số cập nhật tương ứng.
3. **Given** đang ở Dashboard chế độ Tuần, **When** chuyển sang chế độ Ngày, **Then** chỉ hiển thị giao dịch trong ngày hôm nay.
4. **Given** không có giao dịch nào trong kỳ được chọn, **When** xem Dashboard, **Then** hiển thị tổng thu = 0, tổng chi = 0, số dư = 0 cùng thông báo "Chưa có giao dịch nào".
5. **Given** có nhiều giao dịch, **When** xem biểu đồ tròn phân bổ theo category trên Dashboard, **Then** mỗi category hiển thị đúng tỷ lệ phần trăm và tên.

---

### User Story 3 — Quản lý danh mục (Category) (Priority: P3)

Người dùng muốn tạo, chỉnh sửa danh mục tùy chỉnh (tên, loại thu/chi, icon, màu sắc) để phân loại giao dịch phù hợp với nhu cầu cá nhân.

**Why this priority**: Hệ thống đã có category mặc định nên đây là tính năng nâng cao, không ảnh hưởng đến luồng nhập liệu cơ bản.

**Independent Test**: Tạo category mới "Du lịch" (loại Chi tiêu, màu xanh lá) → mở form tạo giao dịch → kiểm tra "Du lịch" xuất hiện trong dropdown → tạo giao dịch với category này → kiểm tra giao dịch lưu đúng.

**Acceptance Scenarios**:

1. **Given** người dùng ở trang Danh mục, **When** tạo category "Du lịch" (type = Expense, icon = ✈️, màu = #22C55E), **Then** category xuất hiện trong danh sách và trong dropdown khi tạo giao dịch.
2. **Given** category "Du lịch" đang có 3 giao dịch gắn vào, **When** cố xóa category này, **Then** hệ thống từ chối và hiển thị thông báo "Không thể xóa danh mục đang có giao dịch".
3. **Given** category mặc định "Ăn uống" tồn tại, **When** người dùng chỉnh sửa tên thành "Food & Drink", **Then** tất cả giao dịch đã gắn category này hiển thị tên mới.
4. **Given** người dùng tạo category mới, **When** để trống trường "Tên danh mục", **Then** form báo lỗi và không lưu.

---

### User Story 4 — Lọc, tìm kiếm giao dịch (Priority: P4)

Người dùng muốn tìm nhanh các giao dịch theo từ khóa, khoảng thời gian, danh mục, loại (thu/chi) hoặc khoảng số tiền.

**Why this priority**: Khi dữ liệu tích lũy nhiều, khả năng lọc/tìm kiếm là cần thiết nhưng không cần thiết cho MVP ban đầu.

**Independent Test**: Tạo ít nhất 5 giao dịch đa dạng → nhập từ khóa vào ô tìm kiếm → kiểm tra chỉ hiển thị giao dịch có mô tả khớp; áp dụng bộ lọc "Tháng này + Chi tiêu + Ăn uống" → kiểm tra kết quả chính xác.

**Acceptance Scenarios**:

1. **Given** danh sách có 10 giao dịch, **When** nhập "Bữa trưa" vào ô tìm kiếm, **Then** chỉ hiển thị các giao dịch có mô tả chứa "Bữa trưa" (không phân biệt hoa thường).
2. **Given** danh sách đang hiển thị, **When** áp dụng filter "Loại = Chi tiêu" và "Danh mục = Di chuyển", **Then** chỉ hiển thị giao dịch chi tiêu thuộc danh mục Di chuyển.
3. **Given** filter đang được áp dụng, **When** nhấn "Xóa bộ lọc", **Then** danh sách trở về trạng thái hiển thị toàn bộ giao dịch.
4. **Given** danh sách đang hiển thị, **When** chọn sắp xếp theo "Số tiền giảm dần", **Then** giao dịch nhiều tiền nhất xuất hiện đầu tiên.
5. **Given** không có giao dịch nào khớp với bộ lọc, **When** áp dụng filter, **Then** hiển thị thông báo "Không tìm thấy giao dịch phù hợp".

---

### User Story 5 — Export CSV (Priority: P5)

Người dùng muốn xuất dữ liệu giao dịch (toàn bộ hoặc theo bộ lọc hiện tại) ra file CSV để lưu trữ hoặc mở trong Excel.

**Why this priority**: Tính năng backup/export hữu ích nhưng không ảnh hưởng đến trải nghiệm hàng ngày.

**Independent Test**: Tạo 3 giao dịch → nhấn "Export CSV" → kiểm tra file tải về đúng tên (`expense_tracker_YYYY-MM-DD.csv`), đúng cột, đúng nội dung UTF-8, mở được trong Excel.

**Acceptance Scenarios**:

1. **Given** có 5 giao dịch, **When** nhấn "Export CSV" (không filter), **Then** file CSV tải về chứa đúng 5 dòng dữ liệu + header, với UTF-8 BOM.
2. **Given** đang áp dụng filter "Tháng này + Chi tiêu", **When** nhấn "Export CSV", **Then** file chỉ chứa các giao dịch khớp bộ lọc.
3. **Given** file CSV được xuất, **When** mở bằng Excel, **Then** các cột (Ngày, Loại, Danh mục, Số tiền, Mô tả) hiển thị đúng, không bị lỗi ký tự tiếng Việt.
4. **Given** không có giao dịch nào (hoặc bộ lọc trả về rỗng), **When** nhấn "Export CSV", **Then** nút bị disabled hoặc hiển thị thông báo "Không có dữ liệu để xuất".

---

### Edge Cases

- Người dùng nhập số tiền rất lớn (ví dụ: 999.999.999.999 VNĐ) — hệ thống phải lưu và hiển thị đúng, không bị tràn số.
- Người dùng tạo 2 giao dịch cùng ngày, cùng category, cùng số tiền — cả hai phải được lưu và hiển thị riêng biệt (không bị merge).
- Người dùng xóa tất cả giao dịch — Dashboard hiển thị số không, không bị crash.
- localStorage đầy hoặc bị block — hệ thống hiển thị thông báo lỗi rõ ràng thay vì im lặng thất bại.
- Dữ liệu localStorage bị corrupt (JSON không hợp lệ) — hệ thống khởi tạo lại dữ liệu trống và thông báo người dùng.
- Ngày giao dịch trong tương lai (ví dụ: 31/12/2099) — hệ thống phải chấp nhận và lọc đúng theo kỳ.
- Tên category trùng nhau — hệ thống phải cảnh báo hoặc ngăn tạo category trùng tên trong cùng loại (thu/chi).

---

## Requirements *(mandatory)*

### Functional Requirements

#### Transaction Management

- **FR-001**: Hệ thống PHẢI cho phép tạo giao dịch mới với các trường: số tiền (> 0), loại (Thu / Chi), danh mục, ngày, mô tả (tùy chọn).
- **FR-002**: Hệ thống PHẢI cho phép chỉnh sửa giao dịch đã tạo (tất cả các trường).
- **FR-003**: Hệ thống PHẢI thực hiện soft delete khi xóa giao dịch — không xóa vĩnh viễn khỏi storage.
- **FR-004**: Hệ thống PHẢI validate số tiền là số dương; ngày là ngày hợp lệ; danh mục phải tồn tại.
- **FR-005**: Hệ thống PHẢI tự động lưu dữ liệu vào bộ nhớ cục bộ sau mỗi thao tác tạo/sửa/xóa.

#### Category Management

- **FR-006**: Hệ thống PHẢI seed danh mục mặc định khi khởi động lần đầu (ít nhất 5 danh mục Chi tiêu, 2 danh mục Thu nhập).
- **FR-007**: Người dùng PHẢI có thể tạo danh mục tùy chỉnh với: tên, loại (Thu/Chi), icon, màu sắc.
- **FR-008**: Hệ thống PHẢI ngăn xóa danh mục đang có giao dịch gắn vào.
- **FR-009**: Hệ thống PHẢI ngăn tạo danh mục trùng tên trong cùng loại (Thu hoặc Chi).

#### Dashboard & Reports

- **FR-010**: Dashboard PHẢI hiển thị tổng thu, tổng chi, và số dư (= tổng thu − tổng chi) theo kỳ được chọn.
- **FR-011**: Hệ thống PHẢI hỗ trợ 3 chế độ kỳ: Ngày (hôm nay), Tuần (tuần hiện tại), Tháng (tháng hiện tại).
- **FR-012**: Dashboard PHẢI hiển thị biểu đồ tròn phân bổ chi tiêu theo danh mục trong kỳ.
- **FR-013**: Dashboard PHẢI hiển thị biểu đồ cột so sánh thu/chi theo đơn vị thời gian (30 ngày / 12 tuần / 6 tháng gần nhất tương ứng với chế độ kỳ).
- **FR-014**: Dashboard PHẢI hiển thị danh sách top 5 danh mục có tổng chi tiêu cao nhất trong kỳ.

#### Filter & Search

- **FR-015**: Người dùng PHẢI có thể tìm kiếm giao dịch theo từ khóa trong trường mô tả (full-text, không phân biệt hoa thường).
- **FR-016**: Người dùng PHẢI có thể lọc theo: khoảng ngày, danh mục, loại (Thu/Chi), khoảng số tiền.
- **FR-017**: Người dùng PHẢI có thể sắp xếp danh sách theo: ngày (tăng/giảm), số tiền (tăng/giảm), danh mục (A–Z).
- **FR-018**: Hệ thống PHẢI hiển thị số lượng kết quả sau khi áp dụng filter/search.
- **FR-019**: Người dùng PHẢI có thể xóa toàn bộ bộ lọc bằng một thao tác duy nhất.

#### Export CSV

- **FR-020**: Người dùng PHẢI có thể xuất tất cả giao dịch đang hiển thị (có/không filter) ra file CSV.
- **FR-021**: File CSV PHẢI có header: `Ngày,Loại,Danh mục,Số tiền,Mô tả` và UTF-8 BOM để tương thích Excel.
- **FR-022**: Tên file PHẢI theo format `expense_tracker_YYYY-MM-DD.csv` (ngày xuất file).
- **FR-023**: Hệ thống PHẢI disable nút export hoặc hiển thị thông báo khi không có giao dịch để xuất.

### Key Entities

- **Transaction**: Đại diện cho một lần giao dịch tài chính. Thuộc tính: `id`, `amount` (số tiền > 0), `type` (Income | Expense), `categoryId`, `date`, `description` (tùy chọn), `createdAt`, `deletedAt` (soft delete, nullable).
- **Category**: Nhóm phân loại giao dịch. Thuộc tính: `id`, `name`, `type` (Income | Expense), `icon`, `color`, `isDefault` (phân biệt category mặc định và tùy chỉnh).
- **DashboardSummary**: Dữ liệu tổng hợp theo kỳ. Thuộc tính: `period` (Day | Week | Month), `totalIncome`, `totalExpense`, `balance`, `categoryBreakdown[]`, `timeSeriesData[]`.
- **FilterState**: Trạng thái bộ lọc hiện tại. Thuộc tính: `keyword`, `dateRange` (from/to), `categoryIds[]`, `type` (All | Income | Expense), `amountRange` (min/max), `sortBy`, `sortOrder`.

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Người dùng hoàn thành thao tác tạo giao dịch mới trong **dưới 30 giây** (kể từ khi nhấn "Thêm" đến khi giao dịch xuất hiện trong danh sách).
- **SC-002**: Dashboard tải và hiển thị đầy đủ dữ liệu kỳ hiện tại trong **dưới 1 giây** với tập dữ liệu lên đến 1.000 giao dịch.
- **SC-003**: **100%** các trường hợp validation (số tiền âm, để trống bắt buộc, category không tồn tại) được bắt và hiển thị thông báo lỗi rõ ràng — không có lỗi thầm lặng.
- **SC-004**: File CSV được xuất mở đúng trong Excel (không lỗi encoding, cột đúng thứ tự) với **100%** tập dữ liệu thử nghiệm bao gồm ký tự tiếng Việt.
- **SC-005**: Ứng dụng hoạt động đầy đủ khi **offline hoàn toàn** — không có tính năng nào bị vô hiệu hóa do thiếu kết nối mạng.
- **SC-006**: Giao diện responsive — toàn bộ tính năng sử dụng được trên màn hình **320px (mobile)** đến **1440px (desktop)** mà không bị overflow hay mất nội dung.
- **SC-007**: Dữ liệu **không bị mất** sau khi đóng và mở lại trình duyệt — bộ nhớ cục bộ persist đúng cách.
- **SC-008**: Bộ lọc kết hợp (keyword + date range + category + type) trả về kết quả đúng trong **dưới 300ms** với 1.000 giao dịch.
