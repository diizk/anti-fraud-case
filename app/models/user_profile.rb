class UserProfile < ApplicationRecord
  # Validations
  validates :user_id, presence: true, uniqueness: true, numericality: { only_integer: true, greater_than: 0 }

  # Scopes
  scope :recent_accounts, -> { where('first_transaction_at >= ?', 7.days.ago) }

  # Instance methods
  def account_age_days
    # Early return if no first transaction date
    return 0 unless first_transaction_at.present?

    ((Time.current - first_transaction_at) / 1.day).to_i
  end

  def new_account?
    account_age_days < 7
  end
end
