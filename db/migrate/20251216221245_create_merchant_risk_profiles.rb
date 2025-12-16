class CreateMerchantRiskProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :merchant_risk_profiles do |t|
      t.bigint :merchant_id, null: false
      t.integer :total_transactions, default: 0, null: false
      t.integer :fraud_count, default: 0, null: false
      t.decimal :fraud_rate, precision: 5, scale: 2, default: 0.0, null: false
      t.integer :risk_level, default: 0, null: false

      t.timestamps
    end

    add_index :merchant_risk_profiles, :merchant_id, unique: true
    add_index :merchant_risk_profiles, :risk_level
  end
end
