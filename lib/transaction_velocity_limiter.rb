class TransactionVelocityLimiter
  # Load from ENV and define as constants
  VELOCITY_LIMIT = ENV.fetch("VELOCITY_LIMIT", "3").to_i
  VELOCITY_WINDOW_SECONDS = ENV.fetch("VELOCITY_WINDOW_SECONDS", "120").to_i

  def self.check_velocity(user_id)
    cache_key = "velocity:user:#{user_id}"

    begin
      # Atomic increment operation - thread-safe
      new_count = Rails.cache.increment(
        cache_key,
        1,
        expires_in: VELOCITY_WINDOW_SECONDS.seconds,
        initial: 1
      )

      # Check if limit exceeded
      exceeded = new_count > VELOCITY_LIMIT

      Rails.logger.info("Velocity check for user #{user_id}: #{new_count}/#{VELOCITY_LIMIT}")

      exceeded
    rescue => e
      # Fail-open: if cache fails, allow the transaction
      Rails.logger.error("Velocity limiter error: #{e.message}")
      false
    end
  end

  def self.reset_velocity(user_id)
    cache_key = "velocity:user:#{user_id}"
    Rails.cache.delete(cache_key)
  end
end
