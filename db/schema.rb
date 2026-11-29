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

ActiveRecord::Schema[7.1].define(version: 2026_11_28_194316) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "commanders", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "galaxy_id", null: false
    t.string "name", null: false
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["galaxy_id", "name"], name: "index_commanders_on_galaxy_id_and_name", unique: true
    t.index ["galaxy_id"], name: "index_commanders_on_galaxy_id"
    t.index ["user_id", "galaxy_id"], name: "index_commanders_one_active_per_user_and_galaxy", unique: true, where: "((status)::text = 'active'::text)"
    t.index ["user_id"], name: "index_commanders_on_user_id"
  end

  create_table "factions", force: :cascade do |t|
    t.string "name", null: false
    t.integer "user_id", null: false
    t.integer "galaxy_id", null: false
    t.index ["name", "galaxy_id"], name: "index_factions_on_name_and_galaxy_id", unique: true
  end

  create_table "galaxies", force: :cascade do |t|
    t.string "name", null: false
    t.integer "rings"
    t.integer "gm_id"
  end

  create_table "links", force: :cascade do |t|
    t.integer "origin_system_id", null: false
    t.integer "destination_system_id", null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "length", default: 5, null: false
  end

  create_table "systems", force: :cascade do |t|
    t.string "name", null: false
    t.integer "galaxy_id", null: false
    t.integer "census"
    t.integer "max_census"
    t.integer "raw"
    t.integer "infrastructure"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "ring"
    t.float "angle"
    t.integer "faction_id", null: false
    t.integer "ore_reserves", default: 0, null: false
  end

  create_table "unit_classes", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.integer "faction_id"
  end

  create_table "units", force: :cascade do |t|
    t.string "name", null: false
    t.integer "system_id"
    t.integer "destination_id"
    t.integer "faction_id", null: false
    t.integer "unit_class_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "username", null: false
    t.string "authority", default: "user", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.inet "current_sign_in_ip"
    t.inet "last_sign_in_ip"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  add_foreign_key "commanders", "galaxies"
  add_foreign_key "commanders", "users"
end
