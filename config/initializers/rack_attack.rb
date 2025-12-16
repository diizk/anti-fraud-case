# Rack::Attack configuration for API rate limiting and protection against abuse

class Rack::Attack
  # Allow all local traffic
  safelist("allow-localhost") do |req|
    req.ip == "127.0.0.1" || req.ip == "::1"
  end

  # Throttle all requests by IP (60 requests per minute)
  throttle("req/ip", limit: 60, period: 1.minute) do |req|
    req.ip
  end

  # Throttle POST requests to /api/* to 20 requests per minute per IP
  throttle("api/ip", limit: 20, period: 1.minute) do |req|
    req.ip if req.path.start_with?("/api/")
  end

  # Throttle transaction analysis endpoint more strictly (10 requests per minute per IP)
  throttle("transactions/analyze", limit: 10, period: 1.minute) do |req|
    req.ip if req.path == "/api/v1/transactions/analyze" && req.post?
  end

  # Block suspicious requests
  blocklist("block-bad-requests") do |req|
    # Block if user agent is missing
    req.user_agent.blank? if req.path.start_with?("/api/")
  end
end

# Configure cache store for Rack::Attack (uses Rails.cache by default)
Rack::Attack.cache.store = Rails.cache
