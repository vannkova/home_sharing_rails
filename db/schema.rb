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

ActiveRecord::Schema[8.1].define(version: 2026_04_14_134054) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "bookings", force: :cascade do |t|
    t.date "check_in", null: false
    t.date "check_out", null: false
    t.datetime "created_at", null: false
    t.bigint "guest_id", null: false
    t.integer "guests", null: false
    t.bigint "invitation_id"
    t.text "message"
    t.bigint "property_id", null: false
    t.integer "status", default: 1, null: false
    t.datetime "updated_at", null: false
    t.boolean "waiver_accepted", default: false, null: false
    t.index ["guest_id"], name: "index_bookings_on_guest_id"
    t.index ["invitation_id"], name: "index_bookings_on_invitation_id"
    t.index ["property_id"], name: "index_bookings_on_property_id"
  end

  create_table "invitations", force: :cascade do |t|
    t.bigint "accepted_booking_id"
    t.datetime "created_at", null: false
    t.date "from_date", null: false
    t.string "guest_email", null: false
    t.string "guest_name"
    t.bigint "inviter_id", null: false
    t.text "message"
    t.bigint "property_id", null: false
    t.integer "status", default: 0, null: false
    t.date "to_date", null: false
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.index ["inviter_id"], name: "index_invitations_on_inviter_id"
    t.index ["property_id"], name: "index_invitations_on_property_id"
    t.index ["token"], name: "index_invitations_on_token", unique: true
  end

  create_table "properties", force: :cascade do |t|
    t.text "access_info"
    t.text "amenities", default: [], array: true
    t.integer "baths", default: 1, null: false
    t.integer "beds", default: 1, null: false
    t.datetime "created_at", null: false
    t.text "departure_instructions", default: [], array: true
    t.text "description"
    t.string "emergency_contact"
    t.text "house_rules", default: [], array: true
    t.string "image_url"
    t.decimal "lat", precision: 10, scale: 6
    t.decimal "lng", precision: 10, scale: 6
    t.string "location", null: false
    t.integer "max_guests", default: 2, null: false
    t.string "name", null: false
    t.bigint "owner_id", null: false
    t.string "property_type", null: false
    t.datetime "updated_at", null: false
    t.string "wifi_password"
    t.index ["owner_id"], name: "index_properties_on_owner_id"
  end

  create_table "service_contacts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.string "phone"
    t.bigint "property_id", null: false
    t.string "role"
    t.datetime "updated_at", null: false
    t.index ["property_id"], name: "index_service_contacts_on_property_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "avatar"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.boolean "guest", default: false, null: false
    t.boolean "homeowner", default: false, null: false
    t.string "name", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "bookings", "invitations"
  add_foreign_key "bookings", "properties"
  add_foreign_key "bookings", "users", column: "guest_id"
  add_foreign_key "invitations", "properties"
  add_foreign_key "invitations", "users", column: "inviter_id"
  add_foreign_key "properties", "users", column: "owner_id"
  add_foreign_key "service_contacts", "properties"
end
