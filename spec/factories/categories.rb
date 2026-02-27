FactoryBot.define do
  factory :category do
    sequence(:name) { |n| "Category #{n}" }
    transaction_type { 'expense' }
    icon  { '💰' }
    color { '#6B7280' }
    is_default { false }

    trait :income do
      transaction_type { 'income' }
    end

    trait :expense do
      transaction_type { 'expense' }
    end

    trait :default do
      is_default { true }
    end
  end
end
