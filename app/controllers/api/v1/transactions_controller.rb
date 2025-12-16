module Api
  module V1
    class TransactionsController < ApplicationController
      skip_before_action :verify_authenticity_token

      def analyze
        # Validate required parameters
        unless valid_transaction_params?
          return render json: ErrorResponseFormatter.format_error("Invalid payload", missing_params),
                        status: :unprocessable_entity
        end

        # Run fraud detection
        fraud_service = FraudDetectionService.new(transaction_params)
        result = fraud_service.analyze

        # Create transaction record
        transaction = create_transaction_record(result)

        # Early return on save failure
        unless transaction.persisted?
          return render json: ErrorResponseFormatter.format_validation_errors(transaction),
                        status: :unprocessable_entity
        end

        # Create or update user profile
        UserProfileQuery.find_or_create_profile(
          transaction_params[:user_id],
          transaction_params[:transaction_date]
        )

        # Return formatted response
        render json: TransactionResponseFormatter.format_response(transaction), status: :ok
      end

      private

      def transaction_params
        params.permit(
          :transaction_id,
          :merchant_id,
          :user_id,
          :card_number,
          :transaction_date,
          :transaction_amount,
          :device_id
        ).to_h.symbolize_keys
      end

      def valid_transaction_params?
        required_fields = [ :transaction_id, :merchant_id, :user_id, :card_number,
                          :transaction_date, :transaction_amount ]
        required_fields.all? { |field| transaction_params[field].present? }
      end

      def missing_params
        required_fields = [ :transaction_id, :merchant_id, :user_id, :card_number,
                          :transaction_date, :transaction_amount ]
        missing = required_fields.select { |field| transaction_params[field].blank? }
        missing.map { |field| "#{field} can't be blank" }
      end

      def create_transaction_record(fraud_result)
        Transaction.create(
          transaction_id: transaction_params[:transaction_id],
          merchant_id: transaction_params[:merchant_id],
          user_id: transaction_params[:user_id],
          card_number: transaction_params[:card_number],
          transaction_date: transaction_params[:transaction_date],
          transaction_amount: transaction_params[:transaction_amount],
          device_id: transaction_params[:device_id],
          recommendation: fraud_result[:recommendation],
          risk_score: fraud_result[:risk_score],
          denial_reason: fraud_result[:denial_reason]
        )
      end
    end
  end
end
