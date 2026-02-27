class Category < ApplicationRecord
  has_many :transactions, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true, length: { maximum: 100 },
            uniqueness: { scope: :transaction_type, case_sensitive: false,
                          message: 'đã tồn tại trong cùng loại danh mục' }
  validates :transaction_type, presence: true,
            inclusion: { in: %w[income expense] }
  validates :icon, presence: true
  validates :color, presence: true,
            format: { with: /\A#[0-9A-Fa-f]{6}\z/, message: 'phải là mã hex hợp lệ (VD: #FF5733)' }

  # Scopes
  scope :income,             -> { where(transaction_type: 'income') }
  scope :expense,            -> { where(transaction_type: 'expense') }
  scope :default_categories, -> { where(is_default: true) }
  scope :custom,             -> { where(is_default: false) }

  # Helpers
  def deletable?
    transactions.empty?
  end
end
