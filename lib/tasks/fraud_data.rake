require "csv"

namespace :fraud do
  desc "Import transactional data from CSV and seed database"
  task import_csv: :environment do
    csv_file = Rails.root.join("public", "transactional-sample.csv")

    unless File.exist?(csv_file)
      puts "❌ CSV file not found at #{csv_file}"
      exit 1
    end

    puts "🚀 Starting CSV import from #{csv_file}"
    puts "=" * 80

    # Track statistics
    stats = {
      total: 0,
      transactions_created: 0,
      chargebacks_created: 0,
      merchant_profiles_created: 0,
      user_profiles_created: 0,
      errors: 0
    }

    CSV.foreach(csv_file, headers: true) do |row|
      stats[:total] += 1

      begin
        # Parse transaction data
        transaction_id = row["transaction_id"].to_i
        merchant_id = row["merchant_id"].to_i
        user_id = row["user_id"].to_i
        card_number = row["card_number"]
        transaction_date = DateTime.parse(row["transaction_date"])
        transaction_amount = row["transaction_amount"].to_f
        device_id = row["device_id"].present? ? row["device_id"].to_i : nil
        has_cbk = row["has_cbk"]&.upcase == "TRUE"

        # Skip if transaction already exists
        if Transaction.exists?(transaction_id: transaction_id)
          print "."
          next
        end

        # Create transaction record
        transaction = Transaction.create!(
          transaction_id: transaction_id,
          merchant_id: merchant_id,
          user_id: user_id,
          card_number: card_number,
          transaction_date: transaction_date,
          transaction_amount: transaction_amount,
          device_id: device_id,
          recommendation: :approved, # Import data is historical
          risk_score: 0
        )
        stats[:transactions_created] += 1

        # Create chargeback if has_cbk is true
        if has_cbk
          Chargeback.create!(
            user_id: user_id,
            transaction_id: transaction_id,
            reported_at: transaction_date + 7.days # Assume reported 7 days later
          )
          stats[:chargebacks_created] += 1
        end

        # Find or create merchant risk profile
        merchant_profile = MerchantRiskProfile.find_or_initialize_by(merchant_id: merchant_id)
        if merchant_profile.new_record?
          stats[:merchant_profiles_created] += 1
        end
        merchant_profile.update_fraud_statistics(has_cbk)

        # Find or create user profile
        user_profile = UserProfile.find_or_initialize_by(user_id: user_id)
        if user_profile.new_record?
          user_profile.first_transaction_at = transaction_date
          user_profile.save!
          stats[:user_profiles_created] += 1
        end

        # Progress indicator
        print "✓" if stats[:total] % 100 == 0

      rescue => e
        stats[:errors] += 1
        puts "\n❌ Error on row #{stats[:total]}: #{e.message}"
      end
    end

    # Print summary
    puts "\n"
    puts "=" * 80
    puts "📊 Import Summary"
    puts "=" * 80
    puts "Total rows processed:         #{stats[:total]}"
    puts "Transactions created:         #{stats[:transactions_created]}"
    puts "Chargebacks created:          #{stats[:chargebacks_created]}"
    puts "Merchant profiles created:    #{stats[:merchant_profiles_created]}"
    puts "User profiles created:        #{stats[:user_profiles_created]}"
    puts "Errors:                       #{stats[:errors]}"
    puts "=" * 80

    # Print merchant risk statistics
    puts "\n📈 Merchant Risk Analysis"
    puts "=" * 80
    high_risk_count = MerchantRiskProfile.where(risk_level: :high).count
    medium_risk_count = MerchantRiskProfile.where(risk_level: :medium).count
    low_risk_count = MerchantRiskProfile.where(risk_level: :low).count

    puts "High-risk merchants (>50% fraud):   #{high_risk_count}"
    puts "Medium-risk merchants (20-50%):     #{medium_risk_count}"
    puts "Low-risk merchants (<20%):          #{low_risk_count}"
    puts "=" * 80

    # Clear merchant risk cache
    MerchantRiskQuery.clear_cache

    puts "\n✅ Import completed successfully!"
  end

  desc "Clear all fraud detection data"
  task clear_data: :environment do
    puts "⚠️  Clearing all fraud detection data..."

    Transaction.delete_all
    Chargeback.delete_all
    MerchantRiskProfile.delete_all
    UserProfile.delete_all
    MerchantRiskQuery.clear_cache

    puts "✅ All data cleared!"
  end
end
