require 'rails_helper'

RSpec.describe "Api::V1::Transactions", type: :request do
  describe "POST /api/v1/transactions/analyze" do
    let(:valid_attributes) do
      {
        transaction_id: 123456,
        merchant_id: 111,
        user_id: 999,
        card_number: "434505******9116",
        transaction_date: "2019-11-30T23:16:32.812632",
        transaction_amount: 100,
        device_id: 285475
      }
    end

    context 'with valid parameters' do
      it 'returns approved recommendation for normal transaction' do
        post '/api/v1/transactions/analyze', params: valid_attributes, as: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['transaction_id']).to eq(123456)
        expect(json['recommendation']).to eq('approved')
      end

      it 'creates a transaction record' do
        expect {
          post '/api/v1/transactions/analyze', params: valid_attributes, as: :json
        }.to change(Transaction, :count).by(1)

        transaction = Transaction.last
        expect(transaction.transaction_id).to eq(123456)
        expect(transaction.recommendation).to eq('approved')
      end

      it 'creates user profile if not exists' do
        expect {
          post '/api/v1/transactions/analyze', params: valid_attributes, as: :json
        }.to change(UserProfile, :count).by(1)

        profile = UserProfile.find_by(user_id: 999)
        expect(profile).to be_present
      end
    end

    context 'fraud detection scenarios' do
      it 'denies user with chargeback history' do
        create(:chargeback, user_id: 999)

        post '/api/v1/transactions/analyze', params: valid_attributes, as: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['recommendation']).to eq('denied')
      end

      it 'denies high amount transaction (> $2000 in window)' do
        # First transaction
        post '/api/v1/transactions/analyze',
             params: valid_attributes.merge(transaction_amount: 1800),
             as: :json
        expect(JSON.parse(response.body)['recommendation']).to eq('approved')

        # Second transaction should be denied
        post '/api/v1/transactions/analyze',
             params: valid_attributes.merge(transaction_id: 123457, transaction_amount: 300),
             as: :json

        json = JSON.parse(response.body)
        expect(json['recommendation']).to eq('denied')
      end

      it 'denies 4th transaction within velocity window' do
        3.times do |i|
          post '/api/v1/transactions/analyze',
               params: valid_attributes.merge(transaction_id: 100 + i),
               as: :json
          expect(JSON.parse(response.body)['recommendation']).to eq('approved')
        end

        # 4th transaction
        post '/api/v1/transactions/analyze',
             params: valid_attributes.merge(transaction_id: 104),
             as: :json

        json = JSON.parse(response.body)
        expect(json['recommendation']).to eq('denied')
      end

      it 'denies transaction with high risk score' do
        create(:merchant_risk_profile, :high_risk, merchant_id: 111)
        create(:user_profile, :new_account, user_id: 999)

        post '/api/v1/transactions/analyze',
             params: valid_attributes.merge(transaction_amount: 1600, device_id: nil),
             as: :json

        json = JSON.parse(response.body)
        expect(json['recommendation']).to eq('denied')
      end

      it 'requires manual review for medium risk score' do
        create(:merchant_risk_profile, :high_risk, merchant_id: 111)
        create(:user_profile, :new_account, user_id: 999)

        post '/api/v1/transactions/analyze', params: valid_attributes, as: :json

        json = JSON.parse(response.body)
        expect(json['recommendation']).to eq('manual_review')
      end
    end

    context 'with invalid parameters' do
      it 'returns error when transaction_id is missing' do
        invalid_params = valid_attributes.except(:transaction_id)

        post '/api/v1/transactions/analyze', params: invalid_params, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['error']).to eq('Invalid payload')
        expect(json['details']).to include("transaction_id can't be blank")
      end

      it 'returns error when merchant_id is missing' do
        invalid_params = valid_attributes.except(:merchant_id)

        post '/api/v1/transactions/analyze', params: invalid_params, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['details']).to include("merchant_id can't be blank")
      end

      it 'returns error when multiple required fields are missing' do
        invalid_params = { transaction_id: 123 }

        post '/api/v1/transactions/analyze', params: invalid_params, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['details'].length).to be > 1
      end
    end

    context 'edge cases' do
      it 'allows transaction without device_id' do
        params = valid_attributes.merge(device_id: nil)

        post '/api/v1/transactions/analyze', params: params, as: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['recommendation']).to be_in([ 'approved', 'manual_review', 'denied' ])
      end

      it 'encrypts card number in stored transaction' do
        post '/api/v1/transactions/analyze', params: valid_attributes, as: :json

        transaction = Transaction.last
        expect(transaction.encrypted_card_number).not_to eq(valid_attributes[:card_number])
        expect(transaction.card_number).to eq(valid_attributes[:card_number])
      end
    end
  end
end
