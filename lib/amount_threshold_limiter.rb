class AmountThresholdLimiter
  # Load from ENV and define as constants
  AMOUNT_THRESHOLD = ENV.fetch('AMOUNT_THRESHOLD', '2000').to_f
  AMOUNT_WINDOW_SECONDS = ENV.fetch('AMOUNT_WINDOW_SECONDS', '600').to_i
  LOCK_TIMEOUT = 2 # seconds

  def self.check_amount_limit(user_id, amount)
    cache_key = "amount:user:#{user_id}"
    lock_key = "amount:lock:#{user_id}"

    begin
      # Acquire lock to prevent race conditions
      lock_acquired = acquire_lock(lock_key)

      unless lock_acquired
        Rails.logger.warn("Could not acquire lock for user #{user_id}, allowing transaction")
        return false # Fail-open if lock cannot be acquired
      end

      # Get current transactions from cache
      transactions = Rails.cache.read(cache_key) || []

      # Filter out old transactions (outside the time window)
      current_time = Time.current.to_i
      cutoff_time = current_time - AMOUNT_WINDOW_SECONDS
      transactions = transactions.select { |txn| txn[:timestamp] > cutoff_time }

      # Calculate total amount in window
      total_amount = transactions.sum { |txn| txn[:amount] }
      new_total = total_amount + amount

      # Add current transaction
      transactions << { amount: amount, timestamp: current_time }

      # Save back to cache
      Rails.cache.write(cache_key, transactions, expires_in: AMOUNT_WINDOW_SECONDS.seconds)

      # Release lock
      release_lock(lock_key)

      # Check if threshold exceeded
      exceeded = new_total > AMOUNT_THRESHOLD

      Rails.logger.info("Amount check for user #{user_id}: $#{new_total.round(2)}/$#{AMOUNT_THRESHOLD}")

      exceeded
    rescue => e
      # Ensure lock is released even on error
      release_lock(lock_key)

      # Fail-open: if cache fails, allow the transaction
      Rails.logger.error("Amount threshold limiter error: #{e.message}")
      false
    end
  end

  private

  def self.acquire_lock(lock_key)
    # Try to set lock with expiration (prevents deadlock)
    Rails.cache.write(lock_key, true, unless_exist: true, expires_in: LOCK_TIMEOUT.seconds)
  end

  def self.release_lock(lock_key)
    Rails.cache.delete(lock_key)
  end

  def self.reset_amounts(user_id)
    cache_key = "amount:user:#{user_id}"
    Rails.cache.delete(cache_key)
  end
end
