class ErrorResponseFormatter
  def self.format_error(message, details = nil)
    response = { error: message }
    response[:details] = details if details.present?
    response
  end

  def self.format_validation_errors(record)
    {
      error: "Validation failed",
      details: record.errors.full_messages
    }
  end
end
