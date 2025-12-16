# Configure Rails cache to use memory store for fraud detection rate limiting
# Memory store is fast, simple, and doesn't require Redis
# Note: Data is lost on server restart, which is acceptable for rate limiting

Rails.application.config.cache_store = :memory_store, {
  size: 64.megabytes, # Max cache size
  expires_in: 15.minutes # Default expiration
}
