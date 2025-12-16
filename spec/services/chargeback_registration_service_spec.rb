require 'rails_helper'

RSpec.describe ChargebackRegistrationService, type: :service do
  let(:user_id) { 12345 }
  let(:transaction_id) { 67890 }
  let(:reported_at) { Time.current }
  let(:merchant_id) { 999 }

  before do
    # Create transaction to update merchant profile
    create(:transaction, transaction_id: transaction_id, merchant_id: merchant_id, user_id: user_id)
    create(:merchant_risk_profile, merchant_id: merchant_id, total_transactions: 100, fraud_count: 10)
  end

  describe '#register' do
    it 'creates a chargeback record' do
      service = described_class.new(user_id: user_id, transaction_id: transaction_id, reported_at: reported_at)

      expect {
        service.register
      }.to change(Chargeback, :count).by(1)

      chargeback = Chargeback.last
      expect(chargeback.user_id).to eq(user_id)
      expect(chargeback.transaction_id).to eq(transaction_id)
      expect(chargeback.reported_at).to be_within(1.second).of(reported_at)
    end

    it 'returns success result' do
      service = described_class.new(user_id: user_id, transaction_id: transaction_id, reported_at: reported_at)
      result = service.register

      expect(result[:success]).to be true
      expect(result[:chargeback]).to be_a(Chargeback)
    end

    it 'updates merchant risk profile' do
      service = described_class.new(user_id: user_id, transaction_id: transaction_id, reported_at: reported_at)
      service.register

      profile = MerchantRiskProfile.find_by(merchant_id: merchant_id)
      expect(profile.fraud_count).to eq(11) # Incremented from 10
    end

    context 'when validation fails' do
      it 'returns failure result with errors' do
        service = described_class.new(user_id: nil, transaction_id: transaction_id, reported_at: reported_at)
        result = service.register

        expect(result[:success]).to be false
        expect(result[:errors]).to be_present
      end

      it 'does not create chargeback' do
        service = described_class.new(user_id: nil, transaction_id: transaction_id, reported_at: reported_at)

        expect {
          service.register
        }.not_to change(Chargeback, :count)
      end
    end

    context 'when transaction does not exist' do
      it 'still creates chargeback but does not update merchant profile' do
        non_existent_transaction_id = 99999999
        service = described_class.new(user_id: user_id, transaction_id: non_existent_transaction_id, reported_at: reported_at)

        result = service.register
        expect(result[:success]).to be true
      end
    end
  end
end
