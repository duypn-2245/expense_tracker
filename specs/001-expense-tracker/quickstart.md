# Quickstart: Expense Tracker (Rails + PostgreSQL)

**Branch**: `001-expense-tracker` | **Date**: 2026-02-27

---

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Ruby | 3.3+ | `rbenv install 3.3.0` hoặc `rvm install 3.3.0` |
| Rails | 7.2+ | `gem install rails -v '~> 7.2'` |
| PostgreSQL | 15+ | `brew install postgresql@15` (macOS) / `apt install postgresql-15` (Ubuntu) |
| Node.js | 20+ (cho asset pipeline) | `nvm install 20` |
| Bundler | 2.5+ | `gem install bundler` |

---

## 1. Tạo Rails Project

```bash
# Tạo Rails app với PostgreSQL, Hotwire bundled
rails new expense_tracker \
  --database=postgresql \
  --javascript=importmap \
  --css=tailwind \
  --skip-test          # RSpec thay thế Minitest

cd expense_tracker
```

---

## 2. Gemfile

```ruby
# Gemfile
source 'https://rubygems.org'

gem 'rails', '~> 7.2'
gem 'pg', '~> 1.5'
gem 'puma', '~> 6.0'
gem 'importmap-rails'
gem 'turbo-rails'
gem 'stimulus-rails'
gem 'tailwindcss-rails'
gem 'jbuilder'

# Business logic
gem 'ransack'
gem 'pagy'
gem 'groupdate'
gem 'chartkick'

# Code quality
gem 'rubocop-rails-omakase', require: false

group :development, :test do
  gem 'debug'
  gem 'rspec-rails'
  gem 'factory_bot_rails'
  gem 'faker'
end

group :test do
  gem 'shoulda-matchers'
  gem 'capybara'
  gem 'selenium-webdriver'
end
```

```bash
bundle install
```

---

## 3. Database Setup

```bash
# Cấu hình config/database.yml (đã có sẵn từ --database=postgresql)
# Chỉnh sửa username/password nếu cần

# Tạo databases
rails db:create

# Chạy migrations (sau khi tạo)
rails db:migrate

# Seed default categories (FR-006)
rails db:seed
```

---

## 4. Cài đặt RSpec

```bash
rails generate rspec:install
```

```ruby
# spec/spec_helper.rb — thêm Shoulda::Matchers config
Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end

# spec/rails_helper.rb — thêm FactoryBot
RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods
end
```

---

## 5. Cài đặt pg_trgm extension

```bash
# Tạo migration
rails generate migration EnablePgTrgm
```

```ruby
# db/migrate/YYYYMMDD_enable_pg_trgm.rb
class EnablePgTrgm < ActiveRecord::Migration[7.2]
  def up
    enable_extension 'pg_trgm'
    add_index :transactions, :description, using: :gin,
              opclass: :gin_trgm_ops, name: 'idx_transactions_description_trgm'
  end

  def down
    remove_index :transactions, name: 'idx_transactions_description_trgm'
    disable_extension 'pg_trgm'
  end
end
```

```bash
rails db:migrate
```

---

## 6. Chạy ứng dụng

```bash
# Development server
bin/dev  # Chạy Rails + Tailwind watcher song song (Procfile.dev)

# Hoặc riêng lẻ
rails server           # http://localhost:3000
bin/rails tailwindcss:watch  # Tailwind watch
```

Mở trình duyệt tại: `http://localhost:3000` → Tự động redirect đến Dashboard.

---

## 7. Chạy Test Suite

```bash
# Toàn bộ
bundle exec rspec

# Chỉ models
bundle exec rspec spec/models/

# Chỉ services
bundle exec rspec spec/services/

# System tests (cần Chrome/ChromeDriver)
bundle exec rspec spec/system/

# Với coverage (thêm simplecov nếu muốn)
bundle exec rspec --format documentation
```

---

## 8. Directory Setup (tạo thủ công)

```bash
mkdir -p app/services
mkdir -p app/views/shared
mkdir -p app/views/exports
mkdir -p app/controllers/exports

# Generate models
rails generate model Category name:string transaction_type:string icon:string color:string is_default:boolean
rails generate model Transaction amount:decimal{15-2} transaction_type:string category:references date:date description:text deleted_at:datetime

# Generate controllers
rails generate controller Dashboard index
rails generate controller Transactions index new edit
rails generate controller Categories index new edit
rails generate controller Exports::Transactions index
```

---

## 9. Environment Variables

Không cần `.env` file đặc biệt cho development. Chỉ cần `config/database.yml` đúng.

```yaml
# config/database.yml (mặc định Rails)
default: &default
  adapter: postgresql
  encoding: unicode
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>

development:
  <<: *default
  database: expense_tracker_development

test:
  <<: *default
  database: expense_tracker_test
```

---

## 10. Key URLs Sau Khi Setup

| URL | Description |
|-----|-------------|
| `http://localhost:3000` | Dashboard (trang mặc định) |
| `http://localhost:3000/transactions` | Danh sách giao dịch |
| `http://localhost:3000/categories` | Quản lý danh mục |
| `http://localhost:3000/exports/transactions.csv` | Download CSV |
