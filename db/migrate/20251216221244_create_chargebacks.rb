class CreateChargebacks < ActiveRecord::Migration[8.1]
  def change
    create_table :chargebacks do |t|
      t.bigint :user_id, null: false
      t.bigint :transaction_id, null: false
      t.datetime :reported_at, null: false

      t.timestamps
    end

    add_index :chargebacks, :user_id
    add_index :chargebacks, :transaction_id
  end
end
