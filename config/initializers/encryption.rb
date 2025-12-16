# Encryption configuration for sensitive data (credit card numbers)
# Uses AES-256-GCM for strong encryption

AttrEncrypted.configure do |config|
  config.algorithm = 'aes-256-gcm'
  config.key = ENV.fetch('ENCRYPTION_KEY') do
    raise 'ENCRYPTION_KEY environment variable must be set. Run: bin/rails secret'
  end
end
