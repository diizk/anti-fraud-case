require 'rails_helper'

RSpec.describe Chargeback, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:user_id) }
    it { should validate_presence_of(:transaction_id) }
    it { should validate_presence_of(:reported_at) }

    it { should validate_numericality_of(:user_id).only_integer.is_greater_than(0) }
    it { should validate_numericality_of(:transaction_id).only_integer.is_greater_than(0) }
  end

  describe 'scopes' do
    let!(:user1) { 12345 }
    let!(:user2) { 67890 }
    let!(:transaction1) { 111 }

    let!(:chargeback1) { create(:chargeback, user_id: user1, transaction_id: transaction1) }
    let!(:chargeback2) { create(:chargeback, user_id: user2) }
    let!(:recent_chargeback) { create(:chargeback, user_id: user1, reported_at: 1.day.ago) }
    let!(:old_chargeback) { create(:chargeback, user_id: user1, reported_at: 10.days.ago) }

    describe '.by_user' do
      it 'returns chargebacks for specific user' do
        expect(Chargeback.by_user(user1)).to include(chargeback1, recent_chargeback, old_chargeback)
        expect(Chargeback.by_user(user1)).not_to include(chargeback2)
      end
    end

    describe '.by_transaction' do
      it 'returns chargebacks for specific transaction' do
        expect(Chargeback.by_transaction(transaction1)).to include(chargeback1)
        expect(Chargeback.by_transaction(transaction1)).not_to include(chargeback2)
      end
    end

    describe '.recent' do
      it 'orders chargebacks by reported_at descending' do
        # Verify ordering: most recent first
        result = Chargeback.recent.to_a
        expect(result.size).to eq(4)

        # Verify each chargeback is ordered by reported_at descending
        result.each_cons(2) do |current, next_cb|
          expect(current.reported_at).to be >= next_cb.reported_at
        end
      end
    end
  end
end
