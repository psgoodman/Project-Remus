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

ActiveRecord::Schema[7.1].define(version: 2026_12_27_015115) do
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

  create_table "fleets", force: :cascade do |t|
    t.bigint "commander_id", null: false
    t.bigint "origin_system_id", null: false
    t.bigint "destination_system_id", null: false
    t.string "name", null: false
    t.integer "distance_remaining", default: 0, null: false
    t.integer "credits", default: 0, null: false
    t.integer "bioplasm", default: 0, null: false
    t.jsonb "cargo", default: {}, null: false
    t.text "standing_orders"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "flagship_id"
    t.bigint "construction_target_id"
    t.index ["commander_id", "name"], name: "index_fleets_on_commander_id_and_name", unique: true
    t.index ["commander_id"], name: "index_fleets_on_commander_id"
    t.index ["construction_target_id"], name: "index_fleets_on_construction_target_id"
    t.index ["destination_system_id"], name: "index_fleets_on_destination_system_id"
    t.index ["flagship_id"], name: "index_fleets_on_flagship_id"
    t.index ["origin_system_id"], name: "index_fleets_on_origin_system_id"
  end

  create_table "galaxies", force: :cascade do |t|
    t.string "name", null: false
    t.integer "rings"
    t.integer "gm_id"
    t.integer "game_day", default: 0, null: false
  end

  create_table "links", force: :cascade do |t|
    t.integer "origin_system_id", null: false
    t.integer "destination_system_id", null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "length", default: 5, null: false
  end

  create_table "log_entries", force: :cascade do |t|
    t.bigint "galaxy_id", null: false
    t.string "subject_type"
    t.bigint "subject_id"
    t.string "subject_name", null: false
    t.integer "game_day", null: false
    t.string "kind", null: false
    t.jsonb "changes_data", default: {}, null: false
    t.string "summary", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["galaxy_id", "game_day"], name: "index_log_entries_on_galaxy_id_and_game_day"
    t.index ["galaxy_id"], name: "index_log_entries_on_galaxy_id"
    t.index ["subject_type", "subject_id"], name: "index_log_entries_on_subject"
  end

  create_table "ship_designs", force: :cascade do |t|
    t.bigint "galaxy_id", null: false
    t.bigint "creator_id"
    t.string "name", null: false
    t.string "code", null: false
    t.text "description"
    t.text "special_modules"
    t.integer "projectile_attack", default: 0, null: false
    t.integer "projectile_defense", default: 0, null: false
    t.integer "beam_attack", default: 0, null: false
    t.integer "beam_defense", default: 0, null: false
    t.integer "jump_power", default: 1, null: false
    t.integer "mining", default: 0, null: false
    t.integer "construction", default: 0, null: false
    t.integer "cargo_capacity", null: false
    t.integer "size", null: false
    t.integer "purchase_price"
    t.jsonb "resource_costs", default: {}, null: false
    t.integer "build_days"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["creator_id"], name: "index_ship_designs_on_creator_id"
    t.index ["galaxy_id", "code"], name: "index_ship_designs_on_galaxy_id_and_code", unique: true
    t.index ["galaxy_id", "name"], name: "index_ship_designs_on_galaxy_id_and_name", unique: true
    t.index ["galaxy_id"], name: "index_ship_designs_on_galaxy_id"
  end

  create_table "ships", force: :cascade do |t|
    t.bigint "fleet_id", null: false
    t.bigint "ship_design_id", null: false
    t.string "name"
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fleet_id"], name: "index_ships_on_fleet_id"
    t.index ["ship_design_id"], name: "index_ships_on_ship_design_id"
  end

  create_table "structures", force: :cascade do |t|
    t.bigint "system_id", null: false
    t.string "kind", null: false
    t.string "name", null: false
    t.bigint "owner_id"
    t.bigint "parent_id"
    t.string "status", default: "online", null: false
    t.integer "build_progress", default: 0, null: false
    t.integer "build_total", default: 0, null: false
    t.jsonb "data", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "level", default: 1, null: false
    t.index ["owner_id"], name: "index_structures_on_owner_id"
    t.index ["parent_id"], name: "index_structures_on_parent_id"
    t.index ["system_id", "kind"], name: "index_structures_on_system_id_and_kind"
    t.index ["system_id"], name: "index_structures_on_system_id"
  end

  create_table "systems", force: :cascade do |t|
    t.string "name", null: false
    t.integer "galaxy_id", null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "ring"
    t.float "angle"
    t.integer "ore_reserves", default: 0, null: false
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
  add_foreign_key "fleets", "commanders"
  add_foreign_key "fleets", "ships", column: "flagship_id", on_delete: :nullify
  add_foreign_key "fleets", "structures", column: "construction_target_id", on_delete: :nullify
  add_foreign_key "fleets", "systems", column: "destination_system_id"
  add_foreign_key "fleets", "systems", column: "origin_system_id"
  add_foreign_key "log_entries", "galaxies"
  add_foreign_key "ship_designs", "commanders", column: "creator_id", on_delete: :nullify
  add_foreign_key "ship_designs", "galaxies"
  add_foreign_key "ships", "fleets"
  add_foreign_key "ships", "ship_designs"
  add_foreign_key "structures", "commanders", column: "owner_id", on_delete: :nullify
  add_foreign_key "structures", "structures", column: "parent_id", on_delete: :cascade
  add_foreign_key "structures", "systems"
end
