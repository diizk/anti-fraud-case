module Api
  module V1
    class ChargebacksController < ApplicationController
      skip_before_action :verify_authenticity_token

      def create
        # Validate required parameters
        unless valid_chargeback_params?
          return render json: ErrorResponseFormatter.format_error("Invalid payload", missing_params),
                        status: :unprocessable_entity
        end

        # Register chargeback
        service = ChargebackRegistrationService.new(chargeback_params)
        result = service.register

        # Early return on failure
        unless result[:success]
          return render json: ErrorResponseFormatter.format_error("Failed to register chargeback", result[:errors]),
                        status: :unprocessable_entity
        end

        # Success response
        render json: {
          message: "Chargeback recorded successfully",
          user_id: chargeback_params[:user_id]
        }, status: :created
      end

      private

      def chargeback_params
        params.permit(:user_id, :transaction_id, :reported_at).to_h.symbolize_keys
      end

      def valid_chargeback_params?
        [ :user_id, :transaction_id ].all? { |field| chargeback_params[field].present? }
      end

      def missing_params
        required_fields = [ :user_id, :transaction_id ]
        missing = required_fields.select { |field| chargeback_params[field].blank? }
        missing.map { |field| "#{field} can't be blank" }
      end
    end
  end
end
