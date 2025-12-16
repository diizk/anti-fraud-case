class Transaction < ApplicationRecord
  # Enums for recommendation and risk level
  enum :recommendation, { approved: 0, denied: 1, manual_review: 2 }, validate: true

  # Encryption for card_number
  attr_encrypted :card_number,
                 key: [ ENV["ENCRYPTION_KEY"] ].pack("H*"),
                 algorithm: "aes-256-gcm",
                 mode: :per_attribute_iv

  # Validations
  validates :transaction_id, presence: true, uniqueness: true, numericality: { only_integer: true, greater_than: 0 }
  validates :merchant_id, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :user_id, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :card_number, presence: true
  validates :transaction_date, presence: true
  validates :transaction_amount, presence: true, numericality: { greater_than: 0 }
  validates :recommendation, presence: true
  validates :risk_score, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

  # Scopes
  scope :by_user, ->(user_id) { where(user_id: user_id) }
  scope :by_merchant, ->(merchant_id) { where(merchant_id: merchant_id) }
  scope :by_device, ->(device_id) { where(device_id: device_id) }
  scope :recent, -> { order(transaction_date: :desc) }
  scope :fraudulent, -> { where(recommendation: :denied) }
end
