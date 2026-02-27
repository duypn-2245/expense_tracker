class Transaction < ApplicationRecord
  include SoftDeletable

  belongs_to :category

  # Validations
  validates :amount, presence: true,
            numericality: { greater_than: 0, message: 'phải lớn hơn 0' }
  validates :transaction_type, presence: true,
            inclusion: { in: %w[income expense] }
  validates :category, presence: true
  validates :date, presence: true

  # Validate category type matches transaction type
  validate :category_type_matches

  # Scopes
  scope :income,    -> { where(transaction_type: 'income') }
  scope :expense,   -> { where(transaction_type: 'expense') }
  scope :in_period, ->(range) { where(date: range) }
  scope :recent,    -> { order(date: :desc, created_at: :desc) }

  # Ransack allowlist
  def self.ransackable_attributes(auth_object = nil)
    %w[amount category_id date description transaction_type]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[category]
  end

  # Sync transaction_type with category before validation
  before_validation :sync_transaction_type_with_category

  private

  def sync_transaction_type_with_category
    self.transaction_type = category.transaction_type if category.present?
  end

  def category_type_matches
    return unless category && transaction_type
    unless category.transaction_type == transaction_type
      errors.add(:category, 'không phù hợp với loại giao dịch')
    end
  end
end
