# Expense Tracker Constitution

## Core Principles

### I. Data Integrity First
Mọi giao dịch tài chính phải được ghi nhận chính xác và đầy đủ:
- Mỗi Transaction phải có: số tiền, loại (thu/chi), ngày, category
- Không cho phép xóa vĩnh viễn - sử dụng soft delete để giữ lịch sử
- Validation nghiêm ngặt: số tiền > 0, ngày hợp lệ, category tồn tại
- Tự động backup dữ liệu định kỳ vào localStorage

### II. User Experience Simplicity
Giao diện đơn giản, trực quan cho người dùng phổ thông:
- Tối đa 3 click để hoàn thành một thao tác
- Dashboard hiển thị tổng quan ngay khi mở app
- Form nhập liệu tối giản với smart defaults
- Responsive design - hoạt động tốt trên mobile và desktop

### III. Component-Based Architecture
Kiến trúc modular với React components:
- Mỗi feature là một module độc lập (Transaction, Category, Dashboard, Report)
- Shared components: Button, Input, Modal, Table, Chart
- Custom hooks cho business logic: useTransactions, useCategories, useFilter
- Context API cho global state management

### IV. Type Safety (NON-NEGOTIABLE)
TypeScript bắt buộc cho toàn bộ codebase:
- Strict mode enabled - không sử dụng `any` type
- Interface định nghĩa rõ ràng cho tất cả entities
- Enum cho các giá trị cố định (TransactionType, Period)
- Generic types cho reusable components

### V. Offline-First Design
Ứng dụng hoạt động hoàn toàn offline:
- LocalStorage là nguồn dữ liệu chính
- Không phụ thuộc backend/API external
- Export/Import CSV cho backup và migration
- Service Worker cho PWA capabilities (future)

## Technology Stack

### Frontend
- **Framework**: React 18+ với TypeScript
- **Build Tool**: Vite
- **Styling**: Tailwind CSS
- **Charts**: Recharts hoặc Chart.js
- **Icons**: Lucide React
- **Date Handling**: date-fns
- **State Management**: React Context + useReducer

### Data Layer
- **Storage**: localStorage với JSON serialization
- **Schema Versioning**: Migration system cho data updates
- **Export Format**: CSV với UTF-8 encoding

## Feature Requirements

### 1. Transaction Management
- CRUD operations cho transactions
- Fields: id, amount, type (income/expense), categoryId, date, description, createdAt
- Bulk actions: delete multiple, export selected

### 2. Category Management
- Default categories được seed sẵn
- Custom categories do user tạo
- Category có: id, name, type (income/expense), icon, color
- Không xóa được category đang có transactions

### 3. Dashboard & Reports
- Tổng thu, tổng chi, số dư theo period (ngày/tuần/tháng/năm)
- Biểu đồ tròn: phân bổ chi tiêu theo category
- Biểu đồ cột: so sánh thu/chi theo thời gian
- Top categories có chi tiêu cao nhất

### 4. Filter & Search
- Filter by: date range, category, type, amount range
- Full-text search trong description
- Sort by: date, amount, category
- Pagination với infinite scroll hoặc page numbers

### 5. Export CSV
- Xuất toàn bộ hoặc filtered transactions
- Columns: Date, Type, Category, Amount, Description
- UTF-8 BOM cho Excel compatibility
- Filename format: expense_tracker_YYYY-MM-DD.csv

## Development Workflow

### Code Organization
```
src/
├── components/          # Reusable UI components
│   ├── ui/             # Base components (Button, Input, Modal)
│   └── features/       # Feature-specific components
├── contexts/           # React Context providers
├── hooks/              # Custom React hooks
├── types/              # TypeScript interfaces & types
├── utils/              # Helper functions
├── data/               # Default data, seeds
└── App.tsx             # Root component
```

### Naming Conventions
- Components: PascalCase (TransactionForm.tsx)
- Hooks: camelCase với prefix "use" (useTransactions.ts)
- Types/Interfaces: PascalCase với prefix "I" optional (Transaction, ITransaction)
- Utils: camelCase (formatCurrency.ts)
- Constants: UPPER_SNAKE_CASE

### Quality Gates
- TypeScript strict mode - no errors
- ESLint rules enforced
- Component có prop types định nghĩa
- Responsive breakpoints tested: mobile (320px), tablet (768px), desktop (1024px+)

## Governance

Constitution này là nguồn truth duy nhất cho dự án Expense Tracker:
- Mọi feature mới phải tuân thủ các principles đã định nghĩa
- Thay đổi constitution cần documented rõ ràng với lý do
- Data schema changes cần migration plan
- Breaking changes phải có deprecation notice

**Version**: 1.0.0 | **Ratified**: 2026-02-27 | **Last Amended**: 2026-02-27
