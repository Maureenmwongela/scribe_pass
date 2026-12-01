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

ActiveRecord::Schema[7.1].define(version: 2026_11_29_141423) do
  create_table "payout_profiles", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "payment_method"
    t.string "account_name"
    t.string "mpesa_phone"
    t.string "bank_name"
    t.string "bank_account_name"
    t.string "bank_account_number"
    t.string "bank_branch"
    t.string "paypal_email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_payout_profiles_on_user_id"
  end

  create_table "reading_articles", force: :cascade do |t|
    t.integer "writing_task_id", null: false
    t.string "title"
    t.string "url"
    t.string "category"
    t.text "description"
    t.integer "position"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["writing_task_id"], name: "index_reading_articles_on_writing_task_id"
  end

  create_table "submissions", force: :cascade do |t|
    t.integer "writing_task_id", null: false
    t.integer "user_id", null: false
    t.text "content", null: false
    t.string "status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "started_at"
    t.datetime "deadline_at"
    t.datetime "submitted_at"
    t.boolean "auto_submitted", default: false, null: false
    t.index ["user_id"], name: "index_submissions_on_user_id"
    t.index ["writing_task_id"], name: "index_submissions_on_writing_task_id"
  end

  create_table "task_earnings", force: :cascade do |t|
    t.integer "submission_id", null: false
    t.integer "user_id", null: false
    t.decimal "amount", precision: 10, scale: 2, default: "10.0", null: false
    t.string "currency", default: "USD", null: false
    t.string "status", default: "pending_review", null: false
    t.datetime "approved_at"
    t.datetime "paid_at"
    t.string "paid_via"
    t.string "payment_reference"
    t.decimal "payout_amount", precision: 12, scale: 2
    t.string "payout_currency"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "withdrawal_status", default: "not_requested", null: false
    t.datetime "withdrawal_requested_at"
    t.datetime "withdrawal_reviewed_at"
    t.index ["submission_id"], name: "index_task_earnings_on_submission_id", unique: true
    t.index ["user_id", "status"], name: "index_task_earnings_on_user_id_and_status"
    t.index ["user_id"], name: "index_task_earnings_on_user_id"
    t.index ["withdrawal_status"], name: "index_task_earnings_on_withdrawal_status"
  end

  create_table "users", force: :cascade do |t|
    t.string "full_name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "admin", default: false, null: false
    t.string "registration_status", default: "unverified", null: false
    t.string "registration_payment_reference"
    t.datetime "registration_payment_submitted_at"
    t.datetime "registration_verified_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["registration_status"], name: "index_users_on_registration_status"
  end

  create_table "writing_tasks", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.text "instructions"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "article_title"
    t.string "article_url"
    t.string "category"
    t.integer "max_words", default: 500, null: false
    t.integer "time_limit_minutes"
    t.boolean "is_trial", default: false, null: false
    t.index ["is_trial"], name: "index_writing_tasks_on_is_trial"
  end

  add_foreign_key "payout_profiles", "users"
  add_foreign_key "reading_articles", "writing_tasks"
  add_foreign_key "submissions", "users"
  add_foreign_key "submissions", "writing_tasks"
  add_foreign_key "task_earnings", "submissions"
  add_foreign_key "task_earnings", "users"
end
