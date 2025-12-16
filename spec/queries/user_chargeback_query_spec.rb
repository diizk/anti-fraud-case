require 'rails_helper'

RSpec.describe UserChargebackQuery, type: :query do
  describe '.has_previous_chargeback?' do
    let(:user_with_chargeback) { 12345 }
    let(:user_without_chargeback) { 67890 }

    before do
      create(:chargeback, user_id: user_with_chargeback)
    end

    it 'returns true when user has chargeback history' do
      expect(described_class.has_previous_chargeback?(user_with_chargeback)).to be true
    end

    it 'returns false when user has no chargeback history' do
      expect(described_class.has_previous_chargeback?(user_without_chargeback)).to be false
    end

    it 'returns true when user has multiple chargebacks' do
      create(:chargeback, user_id: user_with_chargeback)
      create(:chargeback, user_id: user_with_chargeback)

      expect(described_class.has_previous_chargeback?(user_with_chargeback)).to be true
    end
  end
end
