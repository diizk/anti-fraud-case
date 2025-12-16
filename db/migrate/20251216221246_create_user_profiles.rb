class CreateUserProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :user_profiles do |t|
      t.bigint :user_id, null: false
      t.datetime :first_transaction_at

      t.timestamps
    end

    add_index :user_profiles, :user_id, unique: true
  end
end
