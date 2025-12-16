FactoryBot.define do
  factory :merchant_risk_profile do
    sequence(:merchant_id) { |n| n }
    total_transactions { 100 }
    fraud_count { 10 }
    fraud_rate { 10.0 }
    risk_level { :low }

    trait :high_risk do
      total_transactions { 100 }
      fraud_count { 60 }
      fraud_rate { 60.0 }
      risk_level { :high }
    end

    trait :medium_risk do
      total_transactions { 100 }
      fraud_count { 30 }
      fraud_rate { 30.0 }
      risk_level { :medium }
    end

    trait :low_risk do
      total_transactions { 100 }
      fraud_count { 5 }
      fraud_rate { 5.0 }
      risk_level { :low }
    end
  end
end
