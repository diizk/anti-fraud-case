require 'rails_helper'

RSpec.describe Transaction, type: :model do
  subject { build(:transaction) }

  describe 'validations' do
    it { should validate_presence_of(:transaction_id) }
    it { should validate_presence_of(:merchant_id) }
    it { should validate_presence_of(:user_id) }
    it { should validate_presence_of(:card_number) }
    it { should validate_presence_of(:transaction_date) }
    it { should validate_presence_of(:transaction_amount) }
    it { should validate_presence_of(:recommendation) }

    it { should validate_uniqueness_of(:transaction_id) }
    it { should validate_numericality_of(:transaction_id).only_integer.is_greater_than(0) }
    it { should validate_numericality_of(:merchant_id).only_integer.is_greater_than(0) }
    it { should validate_numericality_of(:user_id).only_integer.is_greater_than(0) }
    it { should validate_numericality_of(:transaction_amount).is_greater_than(0) }
    it { should validate_numericality_of(:risk_score).only_integer.is_greater_than_or_equal_to(0).allow_nil }
  end

  describe 'enums' do
    it { should define_enum_for(:recommendation).with_values(approved: 0, denied: 1, manual_review: 2) }
  end

  describe 'scopes' do
    let!(:user1) { 12345 }
    let!(:user2) { 67890 }
    let!(:merchant1) { 111 }
    let!(:merchant2) { 222 }
    let!(:device1) { 999 }

    let!(:transaction1) { create(:transaction, user_id: user1, merchant_id: merchant1, device_id: device1) }
    let!(:transaction2) { create(:transaction, user_id: user2, merchant_id: merchant2) }
    let!(:denied_transaction) { create(:transaction, :denied, user_id: user1) }

    describe '.by_user' do
      it 'returns transactions for specific user' do
        expect(Transaction.by_user(user1)).to include(transaction1, denied_transaction)
        expect(Transaction.by_user(user1)).not_to include(transaction2)
      end
    end

    describe '.by_merchant' do
      it 'returns transactions for specific merchant' do
        expect(Transaction.by_merchant(merchant1)).to include(transaction1)
        expect(Transaction.by_merchant(merchant1)).not_to include(transaction2)
      end
    end

    describe '.by_device' do
      it 'returns transactions for specific device' do
        expect(Transaction.by_device(device1)).to include(transaction1)
        expect(Transaction.by_device(device1)).not_to include(transaction2)
      end
    end

    describe '.recent' do
      it 'orders transactions by transaction_date descending' do
        Transaction.destroy_all # Clear existing transactions
        old_transaction = create(:transaction, transaction_date: 10.days.ago)
        new_transaction = create(:transaction, transaction_date: 1.day.ago)
        expect(Transaction.recent.first).to eq(new_transaction)
      end
    end

    describe '.fraudulent' do
      it 'returns only denied transactions' do
        expect(Transaction.fraudulent).to include(denied_transaction)
        expect(Transaction.fraudulent).not_to include(transaction1, transaction2)
      end
    end
  end

  describe 'card number encryption' do
    let(:card_number) { "1234567890123456" }
    let(:transaction) { create(:transaction, card_number: card_number) }

    it 'encrypts card number' do
      expect(transaction.encrypted_card_number).not_to eq(card_number)
      expect(transaction.encrypted_card_number).to be_present
    end

    it 'decrypts card number' do
      expect(transaction.card_number).to eq(card_number)
    end

    it 'generates unique IV for each transaction' do
      transaction2 = create(:transaction, card_number: card_number)
      expect(transaction.encrypted_card_number_iv).not_to eq(transaction2.encrypted_card_number_iv)
    end
  end
end
