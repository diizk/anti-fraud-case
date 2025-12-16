FactoryBot.define do
  factory :user_profile do
    sequence(:user_id) { |n| n }
    first_transaction_at { 30.days.ago }

    trait :new_account do
      first_transaction_at { 3.days.ago }
    end

    trait :old_account do
      first_transaction_at { 180.days.ago }
    end
  end
end
