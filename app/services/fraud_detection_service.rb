class FraudDetectionService
  # Risk score thresholds (loaded from ENV with defaults)
  HIGH_RISK_SCORE_THRESHOLD = ENV.fetch("HIGH_RISK_SCORE_THRESHOLD", "70").to_i
  MANUAL_REVIEW_SCORE_THRESHOLD = ENV.fetch("MANUAL_REVIEW_SCORE_THRESHOLD", "50").to_i

  # Risk score weights
  RISK_WEIGHT_HIGH_RISK_MERCHANT = 40
  RISK_WEIGHT_HIGH_AMOUNT = 30
  RISK_WEIGHT_MISSING_DEVICE = 20
  RISK_WEIGHT_NEW_USER = 10

  # Thresholds for risk calculation
  HIGH_AMOUNT_THRESHOLD = 1500.0

  def initialize(transaction_data)
    @transaction_data = transaction_data
    @user_id = transaction_data[:user_id]
    @merchant_id = transaction_data[:merchant_id]
    @amount = transaction_data[:transaction_amount].to_f
    @device_id = transaction_data[:device_id]
    @transaction_date = transaction_data[:transaction_date]
  end

  def analyze
    # Run fraud checks in order of priority (fail-fast approach)
    # Each check returns early if denial criteria is met

    # Check 1: User has chargeback history (highest priority - 80% of fraud)
    return deny("User has chargeback history") if check_user_chargeback_history

    # Check 2: Transaction velocity exceeded
    return deny("Too many transactions in short period") if check_transaction_velocity

    # Check 3: Amount threshold exceeded
    return deny("Amount threshold exceeded") if check_amount_threshold

    # Check 4: Calculate risk score for edge cases
    risk_score = calculate_risk_score

    if risk_score >= HIGH_RISK_SCORE_THRESHOLD
      return deny("High risk score", risk_score)
    elsif risk_score >= MANUAL_REVIEW_SCORE_THRESHOLD
      return manual_review("Risk score requires manual review", risk_score)
    end

    # All checks passed - approve transaction
    approve(risk_score)
  end

  private

  def check_user_chargeback_history
    UserChargebackQuery.has_previous_chargeback?(@user_id)
  end

  def check_transaction_velocity
    TransactionVelocityLimiter.check_velocity(@user_id)
  end

  def check_amount_threshold
    AmountThresholdLimiter.check_amount_limit(@user_id, @amount)
  end

  def calculate_risk_score
    score = 0

    # High-risk merchant (+40 points)
    if MerchantRiskQuery.is_high_risk_merchant?(@merchant_id)
      score += RISK_WEIGHT_HIGH_RISK_MERCHANT
      Rails.logger.info("Risk factor: High-risk merchant #{@merchant_id} (+#{RISK_WEIGHT_HIGH_RISK_MERCHANT})")
    end

    # High amount transaction (+30 points)
    if @amount > HIGH_AMOUNT_THRESHOLD
      score += RISK_WEIGHT_HIGH_AMOUNT
      Rails.logger.info("Risk factor: High amount $#{@amount} (+#{RISK_WEIGHT_HIGH_AMOUNT})")
    end

    # Missing device ID (+20 points)
    if @device_id.blank?
      score += RISK_WEIGHT_MISSING_DEVICE
      Rails.logger.info("Risk factor: Missing device_id (+#{RISK_WEIGHT_MISSING_DEVICE})")
    end

    # New user account (+10 points)
    if UserProfileQuery.is_new_user?(@user_id)
      score += RISK_WEIGHT_NEW_USER
      Rails.logger.info("Risk factor: New user account (+#{RISK_WEIGHT_NEW_USER})")
    end

    Rails.logger.info("Total risk score for user #{@user_id}: #{score}")

    score
  end

  def approve(risk_score = 0)
    {
      recommendation: :approved,
      risk_score: risk_score,
      denial_reason: nil
    }
  end

  def deny(reason, risk_score = 0)
    {
      recommendation: :denied,
      risk_score: risk_score,
      denial_reason: reason
    }
  end

  def manual_review(reason, risk_score)
    {
      recommendation: :manual_review,
      risk_score: risk_score,
      denial_reason: reason
    }
  end
end
