FactoryBot.define do
  factory :transaction do
    sequence(:transaction_id) { |n| n }
    merchant_id { Faker::Number.number(digits: 5) }
    user_id { Faker::Number.number(digits: 5) }
    card_number { "#{Faker::Number.number(digits: 6)}******#{Faker::Number.number(digits: 4)}" }
    transaction_date { Faker::Time.between(from: 30.days.ago, to: Time.current) }
    transaction_amount { Faker::Commerce.price(range: 10.0..2000.0) }
    device_id { Faker::Number.number(digits: 6) }
    recommendation { :approved }
    risk_score { 0 }
    denial_reason { nil }

    trait :denied do
      recommendation { :denied }
      risk_score { 70 }
      denial_reason { "High risk score" }
    end

    trait :manual_review do
      recommendation { :manual_review }
      risk_score { 60 }
      denial_reason { "Risk score requires manual review" }
    end

    trait :high_amount do
      transaction_amount { 2500.0 }
    end

    trait :no_device do
      device_id { nil }
    end
  end
end
