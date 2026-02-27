FactoryBot.define do
  factory :transaction do
    amount           { 100_000 }
    transaction_type { 'expense' }
    association      :category
    date             { Date.today }
    description      { 'Test transaction' }
    deleted_at       { nil }

    trait :income do
      transaction_type { 'income' }
      association :category, factory: [:category, :income]
    end

    trait :expense do
      transaction_type { 'expense' }
      association :category, factory: [:category, :expense]
    end

    trait :soft_deleted do
      deleted_at { 1.day.ago }
    end
  end
end
