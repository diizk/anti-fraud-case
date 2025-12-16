require 'rails_helper'

RSpec.describe UserProfileQuery, type: :query do
  describe '.is_new_user?' do
    let(:new_user_id) { 111 }
    let(:old_user_id) { 222 }
    let(:unknown_user_id) { 999 }

    before do
      create(:user_profile, :new_account, user_id: new_user_id)
      create(:user_profile, :old_account, user_id: old_user_id)
    end

    it 'returns true for new user (< 7 days)' do
      expect(described_class.is_new_user?(new_user_id)).to be true
    end

    it 'returns false for old user (>= 7 days)' do
      expect(described_class.is_new_user?(old_user_id)).to be false
    end

    it 'returns false for unknown user' do
      expect(described_class.is_new_user?(unknown_user_id)).to be false
    end
  end

  describe '.account_age_days' do
    it 'returns account age in days' do
      user_id = 333
      create(:user_profile, user_id: user_id, first_transaction_at: 10.days.ago)

      age = described_class.account_age_days(user_id)
      expect(age).to be_between(9, 10)
    end

    it 'returns 0 for non-existent user' do
      expect(described_class.account_age_days(999999)).to eq(0)
    end
  end
end
