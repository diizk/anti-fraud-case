require 'rails_helper'

RSpec.describe AmountThresholdLimiter do
  let(:user_id) { 12345 }

  describe '.check_amount_limit' do
    it 'allows transaction under threshold' do
      expect(described_class.check_amount_limit(user_id, 1000.0)).to be false
    end

    it 'allows transaction exactly at threshold' do
      expect(described_class.check_amount_limit(user_id, 2000.0)).to be false
    end

    it 'denies transaction when cumulative amount exceeds threshold' do
      described_class.check_amount_limit(user_id, 1500.0)
      expect(described_class.check_amount_limit(user_id, 600.0)).to be true
    end

    it 'allows multiple small transactions under threshold' do
      5.times do
        expect(described_class.check_amount_limit(user_id, 300.0)).to be false
      end
    end

    it 'tracks different users separately' do
      user1 = 111
      user2 = 222

      described_class.check_amount_limit(user1, 1800.0)
      expect(described_class.check_amount_limit(user1, 300.0)).to be true

      # User 2 should be unaffected
      expect(described_class.check_amount_limit(user2, 1900.0)).to be false
    end

    it 'uses sliding window (old transactions expire)' do
      # Set a shorter window for testing
      stub_const("#{described_class}::AMOUNT_WINDOW_SECONDS", 2)

      described_class.check_amount_limit(user_id, 1500.0)

      # Wait for first transaction to expire
      sleep(2.1)

      # Should allow new transaction since old one expired
      expect(described_class.check_amount_limit(user_id, 1900.0)).to be false
    end

    it 'properly calculates cumulative amount with multiple transactions' do
      described_class.check_amount_limit(user_id, 500.0)
      described_class.check_amount_limit(user_id, 700.0)
      described_class.check_amount_limit(user_id, 600.0)

      # Total is $1800, so $200 more should be allowed (exactly at threshold)
      expect(described_class.check_amount_limit(user_id, 200.0)).to be false

      # But $300 more should exceed the limit ($1800 + $200 + $300 = $2300)
      expect(described_class.check_amount_limit(user_id, 300.0)).to be true
    end

    it 'uses lock to prevent race conditions' do
      # Verify it uses write with unless_exist which prevents race conditions
      allow(Rails.cache).to receive(:write).and_call_original

      expect(Rails.cache).to receive(:write).with(
        "amount:lock:#{user_id}",
        true,
        hash_including(unless_exist: true, expires_in: anything)
      ).and_call_original

      described_class.check_amount_limit(user_id, 100.0)
    end
  end
end
