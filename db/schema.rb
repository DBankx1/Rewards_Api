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

ActiveRecord::Schema[8.0].define(version: 2026_05_09_162847) do
  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.text "description"
    t.boolean "active", default: true, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active", "position"], name: "index_categories_on_active_and_position"
    t.index ["slug"], name: "index_categories_on_slug", unique: true
  end

  create_table "jwt_denylist", force: :cascade do |t|
    t.string "jti", null: false
    t.datetime "exp", null: false
    t.index ["jti"], name: "index_jwt_denylist_on_jti", unique: true
  end

  create_table "point_ledger", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "redemption_id"
    t.integer "transaction_type", null: false
    t.integer "amount", null: false
    t.integer "balance_after", null: false
    t.text "description"
    t.string "metadata"
    t.datetime "created_at", null: false
    t.index ["redemption_id"], name: "index_point_ledger_on_redemption_id"
    t.index ["user_id", "created_at"], name: "index_point_ledger_on_user_id_and_created_at"
    t.index ["user_id", "transaction_type"], name: "index_point_ledger_on_user_id_and_transaction_type"
    t.index ["user_id"], name: "index_point_ledger_on_user_id"
  end

  create_table "redemptions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "reward_id", null: false
    t.integer "status", default: 0, null: false
    t.integer "points_cost", null: false
    t.string "idempotency_key", null: false
    t.datetime "processed_at"
    t.datetime "failed_at"
    t.string "failure_reason"
    t.string "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["idempotency_key"], name: "index_redemptions_on_idempotency_key", unique: true
    t.index ["reward_id", "status"], name: "index_redemptions_on_reward_id_and_status"
    t.index ["reward_id"], name: "index_redemptions_on_reward_id"
    t.index ["status"], name: "index_redemptions_on_status"
    t.index ["user_id", "created_at"], name: "index_redemptions_on_user_id_and_created_at"
    t.index ["user_id", "status"], name: "index_redemptions_on_user_id_and_status"
    t.index ["user_id"], name: "index_redemptions_on_user_id"
  end

  create_table "rewards", force: :cascade do |t|
    t.integer "category_id", null: false
    t.string "name", null: false
    t.text "description"
    t.integer "points_cost", null: false
    t.integer "stock_quantity"
    t.integer "status", default: 0, null: false
    t.string "image_url"
    t.string "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_rewards_on_category_id"
    t.index ["name"], name: "index_rewards_on_name"
    t.index ["points_cost"], name: "index_rewards_on_points_cost"
    t.index ["status", "category_id"], name: "index_rewards_on_status_and_category_id"
    t.index ["status", "created_at"], name: "index_rewards_on_status_and_created_at"
    t.index ["status", "points_cost"], name: "index_rewards_on_status_and_points_cost"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "name", default: "", null: false
    t.integer "points_balance", default: 0, null: false
    t.integer "lock_version", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["points_balance"], name: "index_users_on_points_balance"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["unlock_token"], name: "index_users_on_unlock_token", unique: true
  end

  add_foreign_key "point_ledger", "redemptions"
  add_foreign_key "point_ledger", "users"
  add_foreign_key "redemptions", "rewards"
  add_foreign_key "redemptions", "users"
  add_foreign_key "rewards", "categories"
end
