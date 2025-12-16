require 'rails_helper'

RSpec.describe FraudDetectionService, type: :service do
  let(:base_transaction_data) do
    {
      transaction_id: 123456,
      merchant_id: 111,
      user_id: 999,
      card_number: "1234567890123456",
      transaction_date: Time.current,
      transaction_amount: 100.0,
      device_id: 777
    }
  end

  describe '#analyze' do
    context 'when user has chargeback history' do
      before do
        create(:chargeback, user_id: 999)
      end

      it 'denies transaction' do
        service = described_class.new(base_transaction_data)
        result = service.analyze

        expect(result[:recommendation]).to eq(:denied)
        expect(result[:denial_reason]).to eq("User has chargeback history")
      end
    end

    context 'when transaction velocity is exceeded' do
      it 'denies 4th transaction within 2 minutes' do
        # First 3 transactions should be approved
        3.times do
          service = described_class.new(base_transaction_data)
          result = service.analyze
          expect(result[:recommendation]).to eq(:approved)
        end

        # 4th transaction should be denied
        service = described_class.new(base_transaction_data)
        result = service.analyze

        expect(result[:recommendation]).to eq(:denied)
        expect(result[:denial_reason]).to eq("Too many transactions in short period")
      end
    end

    context 'when amount threshold is exceeded' do
      it 'denies transaction when cumulative amount > $2000 in 10 minutes' do
        # First transaction of $1500
        transaction1 = base_transaction_data.merge(transaction_amount: 1500.0)
        service1 = described_class.new(transaction1)
        result1 = service1.analyze
        expect(result1[:recommendation]).to eq(:approved)

        # Second transaction of $600 should be denied (total $2100)
        transaction2 = base_transaction_data.merge(transaction_amount: 600.0)
        service2 = described_class.new(transaction2)
        result2 = service2.analyze

        expect(result2[:recommendation]).to eq(:denied)
        expect(result2[:denial_reason]).to eq("Amount threshold exceeded")
      end
    end

    context 'when risk score is high' do
      before do
        create(:merchant_risk_profile, :high_risk, merchant_id: 111)
        create(:user_profile, :new_account, user_id: 999)
      end

      it 'denies transaction with high risk score (>= 70)' do
        # High-risk merchant (40) + High amount (30) + Missing device (20) = 90
        transaction_data = base_transaction_data.merge(
          transaction_amount: 1600.0,
          device_id: nil
        )

        service = described_class.new(transaction_data)
        result = service.analyze

        expect(result[:recommendation]).to eq(:denied)
        expect(result[:risk_score]).to be >= 70
        expect(result[:denial_reason]).to eq("High risk score")
      end

      it 'requires manual review for medium risk score (50-69)' do
        # High-risk merchant (40) + New user (10) = 50
        service = described_class.new(base_transaction_data)
        result = service.analyze

        expect(result[:recommendation]).to eq(:manual_review)
        expect(result[:risk_score]).to be_between(50, 69)
      end
    end

    context 'when transaction is safe' do
      it 'approves transaction with low risk score' do
        service = described_class.new(base_transaction_data)
        result = service.analyze

        expect(result[:recommendation]).to eq(:approved)
        expect(result[:risk_score]).to be < 50
        expect(result[:denial_reason]).to be_nil
      end
    end
  end

  describe '#calculate_risk_score' do
    let(:service) { described_class.new(base_transaction_data) }

    it 'adds 40 points for high-risk merchant' do
      create(:merchant_risk_profile, :high_risk, merchant_id: 111)
      score = service.send(:calculate_risk_score)
      expect(score).to be >= 40
    end

    it 'adds 30 points for high amount (>$1500)' do
      service_instance = described_class.new(base_transaction_data.merge(transaction_amount: 1600.0))
      score = service_instance.send(:calculate_risk_score)
      expect(score).to be >= 30
    end

    it 'adds 20 points for missing device_id' do
      service_instance = described_class.new(base_transaction_data.merge(device_id: nil))
      score = service_instance.send(:calculate_risk_score)
      expect(score).to be >= 20
    end

    it 'adds 10 points for new user (<7 days)' do
      create(:user_profile, :new_account, user_id: 999)
      score = service.send(:calculate_risk_score)
      expect(score).to be >= 10
    end

    it 'combines multiple risk factors' do
      create(:merchant_risk_profile, :high_risk, merchant_id: 111)
      create(:user_profile, :new_account, user_id: 999)
      service_instance = described_class.new(base_transaction_data.merge(
        transaction_amount: 1600.0,
        device_id: nil
      ))

      score = service_instance.send(:calculate_risk_score)
      expect(score).to eq(100) # 40 + 30 + 20 + 10
    end
  end
end
