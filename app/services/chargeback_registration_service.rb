class ChargebackRegistrationService
  def initialize(chargeback_data)
    @user_id = chargeback_data[:user_id]
    @transaction_id = chargeback_data[:transaction_id]
    @reported_at = chargeback_data[:reported_at] || Time.current
  end

  def register
    # Create chargeback record
    chargeback = Chargeback.new(
      user_id: @user_id,
      transaction_id: @transaction_id,
      reported_at: @reported_at
    )

    # Early return on failure
    unless chargeback.save
      Rails.logger.error("Failed to register chargeback: #{chargeback.errors.full_messages}")
      return { success: false, errors: chargeback.errors.full_messages }
    end

    # Success path
    Rails.logger.info("Chargeback registered for user #{@user_id}, transaction #{@transaction_id}")

    # Update merchant risk profile
    update_merchant_risk_profile

    { success: true, chargeback: chargeback }
  end

  private

  def update_merchant_risk_profile
    # Find the original transaction to get merchant_id
    transaction = Transaction.find_by(transaction_id: @transaction_id)
    return unless transaction

    # Find or create merchant risk profile
    profile = MerchantRiskProfile.find_or_initialize_by(merchant_id: transaction.merchant_id)

    # Update fraud statistics
    profile.update_fraud_statistics(true)

    # Clear merchant risk cache
    MerchantRiskQuery.clear_cache

    Rails.logger.info("Updated merchant risk profile for merchant #{transaction.merchant_id}")
  end
end
