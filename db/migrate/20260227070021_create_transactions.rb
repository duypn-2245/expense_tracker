class CreateTransactions < ActiveRecord::Migration[7.2]
  def change
    # Enable pg_trgm for full-text search on description (FR-015)
    execute "CREATE EXTENSION IF NOT EXISTS pg_trgm;"

    create_table :transactions do |t|
      t.decimal    :amount,           null: false, precision: 15, scale: 2
      t.string     :transaction_type, null: false
      t.references :category,         null: false, foreign_key: true
      t.date       :date,             null: false
      t.text       :description
      t.datetime   :deleted_at

      t.timestamps
    end

    # CHECK constraint: amount > 0
    execute "ALTER TABLE transactions ADD CONSTRAINT chk_transactions_amount_positive CHECK (amount > 0);"

    # Performance indexes
    add_index :transactions, :date
    add_index :transactions, :transaction_type
    add_index :transactions, :deleted_at
    add_index :transactions, [:date, :transaction_type],
              where: 'deleted_at IS NULL', name: 'idx_transactions_active_date_type'

    # Full-text search index on description using pg_trgm
    execute "CREATE INDEX idx_transactions_description_trgm ON transactions USING gin (description gin_trgm_ops);"
  end
end
