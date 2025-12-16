# Encryption configuration for sensitive data (credit card numbers)
# Uses AES-256-GCM for strong encryption
# The encryption key is loaded from environment variables

# Ensure encryption key is set
unless ENV["ENCRYPTION_KEY"].present?
  raise "ENCRYPTION_KEY environment variable must be set. Run: bin/rails secret"
end

# AttrEncrypted doesn't use global configuration - it's configured per-model
# This file just validates that the encryption key is available
