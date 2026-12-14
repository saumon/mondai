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

ActiveRecord::Schema[8.1].define(version: 2026_12_14_150000) do
  create_table "comments", force: :cascade do |t|
    t.integer "problem_id", null: false
    t.integer "user_id", null: false
    t.integer "parent_id"
    t.integer "depth", default: 0, null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "index_comments_on_parent_id"
    t.index ["problem_id", "created_at"], name: "index_comments_on_problem_id_and_created_at"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "problems", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "title", null: false
    t.text "description", null: false
    t.string "category", null: false
    t.boolean "anonymous", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_problems_on_created_at"
    t.index ["user_id"], name: "index_problems_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "settings", force: :cascade do |t|
    t.boolean "signup_restricted", default: false, null: false
    t.json "allowed_domains", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "pseudo", null: false
    t.boolean "admin", default: false, null: false
    t.index "lower(pseudo)", name: "index_users_on_lower_pseudo", unique: true
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  create_table "votes", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "problem_id", null: false
    t.integer "value", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["problem_id"], name: "index_votes_on_problem_id"
    t.index ["user_id", "problem_id"], name: "index_votes_on_user_id_and_problem_id", unique: true
    t.index ["user_id"], name: "index_votes_on_user_id"
    t.check_constraint "value IN (-1, 1)", name: "votes_value_is_plus_or_minus_one"
  end

  add_foreign_key "comments", "comments", column: "parent_id"
  add_foreign_key "comments", "problems"
  add_foreign_key "comments", "users"
  add_foreign_key "problems", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "votes", "problems"
  add_foreign_key "votes", "users"
end
