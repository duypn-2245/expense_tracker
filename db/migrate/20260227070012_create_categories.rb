class CreateCategories < ActiveRecord::Migration[7.2]
  def change
    create_table :categories do |t|
      t.string  :name,             null: false, limit: 100
      t.string  :transaction_type, null: false
      t.string  :icon,             null: false, default: '💰'
      t.string  :color,            null: false, default: '#6B7280'
      t.boolean :is_default,       null: false, default: false

      t.timestamps
    end

    add_index :categories, [:name, :transaction_type], unique: true,
              name: 'idx_categories_name_type'
  end
end
