# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_02_27_070021) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_trgm"
  enable_extension "plpgsql"

  create_table "categories", force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.string "transaction_type", null: false
    t.string "icon", default: "💰", null: false
    t.string "color", default: "#6B7280", null: false
    t.boolean "is_default", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name", "transaction_type"], name: "idx_categories_name_type", unique: true
  end

  create_table "transactions", force: :cascade do |t|
    t.decimal "amount", precision: 15, scale: 2, null: false
    t.string "transaction_type", null: false
    t.bigint "category_id", null: false
    t.date "date", null: false
    t.text "description"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_transactions_on_category_id"
    t.index ["date", "transaction_type"], name: "idx_transactions_active_date_type", where: "(deleted_at IS NULL)"
    t.index ["date"], name: "index_transactions_on_date"
    t.index ["deleted_at"], name: "index_transactions_on_deleted_at"
    t.index ["description"], name: "idx_transactions_description_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["transaction_type"], name: "index_transactions_on_transaction_type"
    t.check_constraint "amount > 0::numeric", name: "chk_transactions_amount_positive"
  end

  add_foreign_key "transactions", "categories"
end
