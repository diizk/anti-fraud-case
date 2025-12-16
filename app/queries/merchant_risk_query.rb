class MerchantRiskQuery
  # Cache high-risk merchants for 1 hour
  CACHE_KEY = 'high_risk_merchants'
  CACHE_EXPIRY = 1.hour

  def self.get_merchant_risk_level(merchant_id)
    profile = MerchantRiskProfile.find_by(merchant_id: merchant_id)

    # Early return if no profile exists
    return :low unless profile

    profile.risk_level.to_sym
  end

  def self.high_risk_merchants
    # Early return if cached
    cached = Rails.cache.read(CACHE_KEY)
    return cached if cached.present?

    # Query from database
    merchant_ids = MerchantRiskProfile.where(risk_level: :high).pluck(:merchant_id)

    # Store in cache
    Rails.cache.write(CACHE_KEY, merchant_ids, expires_in: CACHE_EXPIRY)

    merchant_ids
  end

  def self.is_high_risk_merchant?(merchant_id)
    high_risk_merchants.include?(merchant_id)
  end

  def self.clear_cache
    Rails.cache.delete(CACHE_KEY)
  end
end
