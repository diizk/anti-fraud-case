# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2025_12_16_221246) do
  create_table "chargebacks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "reported_at", null: false
    t.bigint "transaction_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["transaction_id"], name: "index_chargebacks_on_transaction_id"
    t.index ["user_id"], name: "index_chargebacks_on_user_id"
  end

  create_table "merchant_risk_profiles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "fraud_count", default: 0, null: false
    t.decimal "fraud_rate", precision: 5, scale: 2, default: "0.0", null: false
    t.bigint "merchant_id", null: false
    t.integer "risk_level", default: 0, null: false
    t.integer "total_transactions", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["merchant_id"], name: "index_merchant_risk_profiles_on_merchant_id", unique: true
    t.index ["risk_level"], name: "index_merchant_risk_profiles_on_risk_level"
  end

  create_table "transactions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "denial_reason"
    t.bigint "device_id"
    t.string "encrypted_card_number", null: false
    t.string "encrypted_card_number_iv"
    t.bigint "merchant_id", null: false
    t.integer "recommendation", default: 0, null: false
    t.integer "risk_score", default: 0
    t.decimal "transaction_amount", precision: 10, scale: 2, null: false
    t.datetime "transaction_date", null: false
    t.bigint "transaction_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["device_id"], name: "index_transactions_on_device_id"
    t.index ["merchant_id"], name: "index_transactions_on_merchant_id"
    t.index ["recommendation"], name: "index_transactions_on_recommendation"
    t.index ["transaction_id"], name: "index_transactions_on_transaction_id", unique: true
    t.index ["user_id"], name: "index_transactions_on_user_id"
  end

  create_table "user_profiles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "first_transaction_at"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_user_profiles_on_user_id", unique: true
  end
end
