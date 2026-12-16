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

ActiveRecord::Schema[8.1].define(version: 2026_12_16_132601) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "quotes", force: :cascade do |t|
    t.string "origin_zip", null: false
    t.string "destination_zip", null: false
    t.decimal "weight_kg", precision: 10, scale: 2, null: false
    t.decimal "volumetric_weight_kg", precision: 10, scale: 2, null: false
    t.decimal "billable_weight_kg", precision: 10, scale: 2, null: false
    t.jsonb "rates_payload", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["origin_zip", "destination_zip"], name: "index_quotes_on_origin_zip_and_destination_zip"
  end

  create_table "shipments", force: :cascade do |t|
    t.bigint "quote_id", null: false
    t.string "carrier", null: false
    t.string "service_level", null: false
    t.string "tracking_number", null: false
    t.string "recipient_email", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.string "status", default: "created", null: false
    t.string "label_s3_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["quote_id"], name: "index_shipments_on_quote_id"
    t.index ["status"], name: "index_shipments_on_status"
    t.index ["tracking_number"], name: "index_shipments_on_tracking_number", unique: true
  end

  create_table "tracking_events", force: :cascade do |t|
    t.bigint "shipment_id", null: false
    t.string "external_event_id", null: false
    t.string "status", null: false
    t.string "description"
    t.datetime "occurred_at", null: false
    t.jsonb "raw_payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_event_id"], name: "index_tracking_events_on_external_event_id", unique: true
    t.index ["shipment_id"], name: "index_tracking_events_on_shipment_id"
  end

  add_foreign_key "shipments", "quotes"
  add_foreign_key "tracking_events", "shipments"
end
