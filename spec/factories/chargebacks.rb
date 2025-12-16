FactoryBot.define do
  factory :chargeback do
    user_id { Faker::Number.number(digits: 5) }
    sequence(:transaction_id) { |n| n }
    reported_at { Faker::Time.between(from: 7.days.ago, to: Time.current) }
  end
end
