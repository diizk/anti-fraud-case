require 'rails_helper'

RSpec.describe MerchantRiskProfile, type: :model do
  subject { build(:merchant_risk_profile) }

  describe 'validations' do
    it { should validate_presence_of(:merchant_id) }
    it { should validate_uniqueness_of(:merchant_id) }
    it { should validate_numericality_of(:merchant_id).only_integer.is_greater_than(0) }
    it { should validate_numericality_of(:total_transactions).only_integer.is_greater_than_or_equal_to(0) }
    it { should validate_numericality_of(:fraud_count).only_integer.is_greater_than_or_equal_to(0) }
    it { should validate_numericality_of(:fraud_rate).is_greater_than_or_equal_to(0) }
  end

  describe 'enums' do
    it { should define_enum_for(:risk_level).with_values(low: 0, medium: 1, high: 2) }
  end

  describe 'scopes' do
    let!(:high_risk_profile) { create(:merchant_risk_profile, :high_risk) }
    let!(:medium_risk_profile) { create(:merchant_risk_profile, :medium_risk) }
    let!(:low_risk_profile) { create(:merchant_risk_profile, :low_risk) }

    describe '.high' do
      it 'returns only high risk merchants' do
        expect(MerchantRiskProfile.high).to include(high_risk_profile)
        expect(MerchantRiskProfile.high).not_to include(medium_risk_profile, low_risk_profile)
      end
    end

    describe '.medium' do
      it 'returns only medium risk merchants' do
        expect(MerchantRiskProfile.medium).to include(medium_risk_profile)
        expect(MerchantRiskProfile.medium).not_to include(high_risk_profile, low_risk_profile)
      end
    end

    describe '.low' do
      it 'returns only low risk merchants' do
        expect(MerchantRiskProfile.low).to include(low_risk_profile)
        expect(MerchantRiskProfile.low).not_to include(high_risk_profile, medium_risk_profile)
      end
    end
  end

  describe '#calculate_fraud_rate' do
    it 'calculates fraud rate correctly' do
      profile = build(:merchant_risk_profile, total_transactions: 100, fraud_count: 25)
      profile.send(:calculate_fraud_rate)
      expect(profile.fraud_rate).to eq(25.0)
    end

    it 'returns 0 when total_transactions is 0' do
      profile = build(:merchant_risk_profile, total_transactions: 0, fraud_count: 0)
      profile.send(:calculate_fraud_rate)
      expect(profile.fraud_rate).to eq(0.0)
    end

    it 'rounds to 2 decimal places' do
      profile = build(:merchant_risk_profile, total_transactions: 3, fraud_count: 1)
      profile.send(:calculate_fraud_rate)
      expect(profile.fraud_rate).to eq(33.33)
    end
  end

  describe '#set_risk_level' do
    it 'sets risk level to high when fraud_rate >= 50%' do
      profile = build(:merchant_risk_profile, fraud_rate: 60.0)
      profile.send(:set_risk_level)
      expect(profile.risk_level).to eq('high')
    end

    it 'sets risk level to medium when fraud_rate >= 20% and < 50%' do
      profile = build(:merchant_risk_profile, fraud_rate: 30.0)
      profile.send(:set_risk_level)
      expect(profile.risk_level).to eq('medium')
    end

    it 'sets risk level to low when fraud_rate < 20%' do
      profile = build(:merchant_risk_profile, fraud_rate: 10.0)
      profile.send(:set_risk_level)
      expect(profile.risk_level).to eq('low')
    end
  end

  describe '#update_fraud_statistics' do
    it 'increments total_transactions, fraud_count and updates fraud_rate and risk_level' do
      profile = create(:merchant_risk_profile, total_transactions: 100, fraud_count: 10, fraud_rate: 10.0, risk_level: :low)
      profile.update_fraud_statistics(true)
      profile.reload

      expect(profile.total_transactions).to eq(101)
      expect(profile.fraud_count).to eq(11)
      expect(profile.fraud_rate).to eq(10.89)
      expect(profile.risk_level).to eq('low')
    end

    it 'updates risk level when crossing thresholds' do
      profile = create(:merchant_risk_profile, total_transactions: 99, fraud_count: 49, fraud_rate: 49.49, risk_level: :medium)
      profile.update_fraud_statistics(true)
      profile.reload

      expect(profile.total_transactions).to eq(100)
      expect(profile.fraud_count).to eq(50)
      expect(profile.fraud_rate).to eq(50.0)
      expect(profile.risk_level).to eq('high')
    end
  end
end
