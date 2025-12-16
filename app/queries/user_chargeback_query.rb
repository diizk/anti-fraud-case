class UserChargebackQuery
  def self.has_previous_chargeback?(user_id)
    Chargeback.exists?(user_id: user_id)
  end

  def self.chargeback_count(user_id)
    Chargeback.where(user_id: user_id).count
  end

  def self.user_ids_with_chargebacks
    Chargeback.distinct.pluck(:user_id)
  end
end
