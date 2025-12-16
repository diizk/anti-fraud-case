require 'rails_helper'

RSpec.describe MerchantRiskQuery, type: :query do
  describe '.is_high_risk_merchant?' do
    let(:high_risk_merchant) { 111 }
    let(:medium_risk_merchant) { 222 }
    let(:low_risk_merchant) { 333 }
    let(:unknown_merchant) { 999 }

    before do
      create(:merchant_risk_profile, :high_risk, merchant_id: high_risk_merchant)
      create(:merchant_risk_profile, :medium_risk, merchant_id: medium_risk_merchant)
      create(:merchant_risk_profile, :low_risk, merchant_id: low_risk_merchant)
    end

    it 'returns true for high-risk merchant' do
      expect(described_class.is_high_risk_merchant?(high_risk_merchant)).to be true
    end

    it 'returns false for medium-risk merchant' do
      expect(described_class.is_high_risk_merchant?(medium_risk_merchant)).to be false
    end

    it 'returns false for low-risk merchant' do
      expect(described_class.is_high_risk_merchant?(low_risk_merchant)).to be false
    end

    it 'returns false for unknown merchant' do
      expect(described_class.is_high_risk_merchant?(unknown_merchant)).to be false
    end

    it 'caches high-risk merchants' do
      # First call - hits database
      expect(described_class.is_high_risk_merchant?(high_risk_merchant)).to be true

      # Second call - should use cache
      expect(MerchantRiskProfile).not_to receive(:where)
      expect(described_class.is_high_risk_merchant?(high_risk_merchant)).to be true
    end
  end

  describe '.get_merchant_risk_level' do
    let(:merchant_id) { 456 }

    it 'returns risk level for existing merchant' do
      create(:merchant_risk_profile, :high_risk, merchant_id: merchant_id)
      expect(described_class.get_merchant_risk_level(merchant_id)).to eq(:high)
    end

    it 'returns nil for non-existent merchant' do
      expect(described_class.get_merchant_risk_level(999999)).to be_nil
    end
  end

  describe '.clear_cache' do
    it 'clears the cached high-risk merchants' do
      merchant_id = 789
      create(:merchant_risk_profile, :high_risk, merchant_id: merchant_id)

      # Load cache
      described_class.is_high_risk_merchant?(merchant_id)

      # Clear cache
      described_class.clear_cache

      # Should hit database again
      expect(MerchantRiskProfile).to receive(:where).and_call_original
      described_class.is_high_risk_merchant?(merchant_id)
    end
  end
end
