class MerchantRiskProfile < ApplicationRecord
  # Enums for risk level
  enum :risk_level, { low: 0, medium: 1, high: 2 }, validate: true

  # Validations
  validates :merchant_id, presence: true, uniqueness: true, numericality: { only_integer: true, greater_than: 0 }
  validates :total_transactions, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :fraud_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :fraud_rate, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  # Callbacks
  before_save :calculate_fraud_rate
  before_save :set_risk_level

  # Class methods
  def self.high_risk_merchants
    where(risk_level: :high).pluck(:merchant_id)
  end

  # Instance methods
  def update_fraud_statistics(is_fraud)
    self.total_transactions += 1
    self.fraud_count += 1 if is_fraud
    calculate_fraud_rate
    set_risk_level
    save
  end

  private

  def calculate_fraud_rate
    # Early return for zero transactions
    unless total_transactions.positive?
      self.fraud_rate = 0.0
      return
    end

    self.fraud_rate = (fraud_count.to_f / total_transactions * 100).round(2)
  end

  def set_risk_level
    self.risk_level = if fraud_rate >= 50.0
                        :high
                      elsif fraud_rate >= 20.0
                        :medium
                      else
                        :low
                      end
  end
end
