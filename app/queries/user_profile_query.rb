class UserProfileQuery
  NEW_USER_THRESHOLD_DAYS = 7

  def self.account_age_days(user_id)
    profile = UserProfile.find_by(user_id: user_id)

    # Early return if no profile exists
    return 0 unless profile

    profile.account_age_days
  end

  def self.is_new_user?(user_id)
    profile = UserProfile.find_by(user_id: user_id)

    # Early return - no profile means not tracked yet, assume not new
    return false unless profile

    profile.new_account?
  end

  def self.find_or_create_profile(user_id, transaction_date)
    profile = UserProfile.find_or_initialize_by(user_id: user_id)

    if profile.new_record?
      profile.first_transaction_at = transaction_date
      profile.save
    end

    profile
  end
end
