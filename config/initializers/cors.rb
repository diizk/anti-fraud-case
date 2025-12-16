# CORS configuration for API access
# Adjust origins as needed for your environment

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    # In development, allow all origins
    # In production, replace with specific domains
    origins "*"

    resource "/api/*",
      headers: :any,
      methods: [ :get, :post, :put, :patch, :delete, :options, :head ],
      expose: [ "Content-Type", "X-RateLimit-Limit", "X-RateLimit-Remaining" ]
  end
end
