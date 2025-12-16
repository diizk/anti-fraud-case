require 'rails_helper'

RSpec.describe "Api::V1::Chargebacks", type: :request do
  describe "POST /api/v1/chargebacks" do
    let(:transaction_id) { 123456 }
    let(:merchant_id) { 999 }
    let(:user_id) { 777 }

    let(:valid_attributes) do
      {
        user_id: user_id,
        transaction_id: transaction_id,
        reported_at: "2019-12-15T10:30:00.000Z"
      }
    end

    before do
      create(:transaction, transaction_id: transaction_id, merchant_id: merchant_id, user_id: user_id)
      create(:merchant_risk_profile, merchant_id: merchant_id, total_transactions: 100, fraud_count: 10)
    end

    context 'with valid parameters' do
      it 'creates a chargeback record' do
        expect {
          post '/api/v1/chargebacks', params: valid_attributes, as: :json
        }.to change(Chargeback, :count).by(1)

        chargeback = Chargeback.last
        expect(chargeback.user_id).to eq(user_id)
        expect(chargeback.transaction_id).to eq(transaction_id)
      end

      it 'returns success response' do
        post '/api/v1/chargebacks', params: valid_attributes, as: :json

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json['message']).to eq('Chargeback recorded successfully')
        expect(json['user_id']).to eq(user_id)
      end

      it 'updates merchant risk profile' do
        post '/api/v1/chargebacks', params: valid_attributes, as: :json

        profile = MerchantRiskProfile.find_by(merchant_id: merchant_id)
        expect(profile.fraud_count).to eq(11) # Incremented from 10
      end

      it 'blocks future transactions for the user' do
        # Register chargeback
        post '/api/v1/chargebacks', params: valid_attributes, as: :json
        expect(response).to have_http_status(:created)

        # Try to make a transaction
        transaction_params = {
          transaction_id: 789,
          merchant_id: 111,
          user_id: user_id,
          card_number: "434505******9116",
          transaction_date: Time.current,
          transaction_amount: 100,
          device_id: 285475
        }

        post '/api/v1/transactions/analyze', params: transaction_params, as: :json

        json = JSON.parse(response.body)
        expect(json['recommendation']).to eq('denied')
      end
    end

    context 'with invalid parameters' do
      it 'returns error when user_id is missing' do
        invalid_params = valid_attributes.except(:user_id)

        post '/api/v1/chargebacks', params: invalid_params, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['error']).to eq('Invalid payload')
        expect(json['details']).to include("user_id can't be blank")
      end

      it 'returns error when transaction_id is missing' do
        invalid_params = valid_attributes.except(:transaction_id)

        post '/api/v1/chargebacks', params: invalid_params, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['details']).to include("transaction_id can't be blank")
      end

      it 'returns error for invalid user_id' do
        invalid_params = valid_attributes.merge(user_id: 0)

        post '/api/v1/chargebacks', params: invalid_params, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context 'edge cases' do
      it 'allows chargeback without reported_at (defaults to current time)' do
        params = valid_attributes.except(:reported_at)

        expect {
          post '/api/v1/chargebacks', params: params, as: :json
        }.to change(Chargeback, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it 'handles non-existent transaction gracefully' do
        params = valid_attributes.merge(transaction_id: 999999999)

        expect {
          post '/api/v1/chargebacks', params: params, as: :json
        }.to change(Chargeback, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it 'allows multiple chargebacks for same user' do
        post '/api/v1/chargebacks', params: valid_attributes, as: :json
        expect(response).to have_http_status(:created)

        second_params = valid_attributes.merge(transaction_id: 987654)
        create(:transaction, transaction_id: 987654, merchant_id: merchant_id, user_id: user_id)

        post '/api/v1/chargebacks', params: second_params, as: :json
        expect(response).to have_http_status(:created)

        expect(Chargeback.where(user_id: user_id).count).to eq(2)
      end
    end
  end
end
