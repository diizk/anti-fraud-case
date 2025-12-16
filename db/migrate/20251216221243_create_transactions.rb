class CreateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :transactions do |t|
      t.bigint :transaction_id, null: false
      t.bigint :merchant_id, null: false
      t.bigint :user_id, null: false
      t.string :encrypted_card_number, null: false
      t.string :encrypted_card_number_iv
      t.datetime :transaction_date, null: false
      t.decimal :transaction_amount, precision: 10, scale: 2, null: false
      t.bigint :device_id
      t.integer :recommendation, default: 0, null: false
      t.integer :risk_score, default: 0
      t.string :denial_reason

      t.timestamps
    end

    add_index :transactions, :transaction_id, unique: true
    add_index :transactions, :merchant_id
    add_index :transactions, :user_id
    add_index :transactions, :device_id
    add_index :transactions, :recommendation
  end
end
