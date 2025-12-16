require 'rails_helper'

RSpec.describe TransactionVelocityLimiter do
  let(:user_id) { 12345 }

  describe '.check_velocity' do
    it 'allows first transaction' do
      expect(described_class.check_velocity(user_id)).to be false
    end

    it 'allows second transaction' do
      described_class.check_velocity(user_id)
      expect(described_class.check_velocity(user_id)).to be false
    end

    it 'allows third transaction' do
      2.times { described_class.check_velocity(user_id) }
      expect(described_class.check_velocity(user_id)).to be false
    end

    it 'denies fourth transaction (exceeds limit of 3)' do
      3.times { described_class.check_velocity(user_id) }
      expect(described_class.check_velocity(user_id)).to be true
    end

    it 'tracks different users separately' do
      user1 = 111
      user2 = 222

      3.times { described_class.check_velocity(user1) }
      expect(described_class.check_velocity(user1)).to be true

      # User 2 should be unaffected
      expect(described_class.check_velocity(user2)).to be false
    end

    it 'uses atomic increment operation' do
      # Verify it uses increment which is atomic
      expect(Rails.cache).to receive(:increment).at_least(:once).and_call_original
      described_class.check_velocity(user_id)
    end

    it 'resets after time window expires' do
      # Set a shorter window for testing
      stub_const("#{described_class}::VELOCITY_WINDOW_SECONDS", 1)

      3.times { described_class.check_velocity(user_id) }
      expect(described_class.check_velocity(user_id)).to be true

      # Wait for window to expire
      sleep(1.1)

      # Should be allowed again
      expect(described_class.check_velocity(user_id)).to be false
    end
  end
end
