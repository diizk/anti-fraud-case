class TransactionResponseFormatter
  def self.format_response(transaction)
    {
      transaction_id: transaction.transaction_id,
      recommendation: transaction.recommendation
    }
  end

  def self.format_detailed_response(transaction)
    {
      transaction_id: transaction.transaction_id,
      recommendation: transaction.recommendation,
      risk_score: transaction.risk_score,
      denial_reason: transaction.denial_reason,
      timestamp: transaction.created_at
    }
  end
end
