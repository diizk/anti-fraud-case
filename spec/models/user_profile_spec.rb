require 'rails_helper'

RSpec.describe UserProfile, type: :model do
  subject { build(:user_profile) }

  describe 'validations' do
    it { should validate_presence_of(:user_id) }
    it { should validate_uniqueness_of(:user_id) }
    it { should validate_numericality_of(:user_id).only_integer.is_greater_than(0) }
  end

  describe 'scopes' do
    describe '.recent_accounts' do
      let!(:new_account) { create(:user_profile, first_transaction_at: 3.days.ago) }
      let!(:old_account) { create(:user_profile, first_transaction_at: 10.days.ago) }

      it 'returns accounts created within last 7 days' do
        expect(UserProfile.recent_accounts).to include(new_account)
        expect(UserProfile.recent_accounts).not_to include(old_account)
      end
    end
  end

  describe '#account_age_days' do
    it 'returns 0 when first_transaction_at is nil' do
      profile = build(:user_profile, first_transaction_at: nil)
      expect(profile.account_age_days).to eq(0)
    end

    it 'calculates account age correctly' do
      profile = create(:user_profile, first_transaction_at: 10.days.ago)
      expect(profile.account_age_days).to be_between(9, 10)
    end

    it 'returns integer value' do
      profile = create(:user_profile, first_transaction_at: 5.days.ago)
      expect(profile.account_age_days).to be_an(Integer)
    end
  end

  describe '#new_account?' do
    it 'returns true for accounts less than 7 days old' do
      profile = create(:user_profile, :new_account)
      expect(profile.new_account?).to be true
    end

    it 'returns false for accounts 7 days or older' do
      profile = create(:user_profile, first_transaction_at: 7.days.ago)
      expect(profile.new_account?).to be false
    end

    it 'returns false for old accounts' do
      profile = create(:user_profile, :old_account)
      expect(profile.new_account?).to be false
    end
  end
end
