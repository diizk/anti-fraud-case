class Chargeback < ApplicationRecord
  # Validations
  validates :user_id, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :transaction_id, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :reported_at, presence: true

  # Scopes
  scope :by_user, ->(user_id) { where(user_id: user_id) }
  scope :by_transaction, ->(transaction_id) { where(transaction_id: transaction_id) }
  scope :recent, -> { order(reported_at: :desc) }
end
