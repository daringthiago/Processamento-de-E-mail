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

ActiveRecord::Schema[7.2].define(version: 2025_10_12_064828) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "customers", force: :cascade do |t|
    t.string "name", null: false
    t.string "email"
    t.string "phone"
    t.string "product_code"
    t.string "subject"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_customers_on_created_at"
    t.index ["email"], name: "index_customers_on_email"
  end

  create_table "email_files", force: :cascade do |t|
    t.string "filename", null: false
    t.text "raw_content", null: false
    t.bigint "customer_id"
    t.bigint "processing_log_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_email_files_on_customer_id"
    t.index ["filename"], name: "index_email_files_on_filename"
    t.index ["processing_log_id"], name: "index_email_files_on_processing_log_id"
  end

  create_table "processing_logs", force: :cascade do |t|
    t.string "filename", null: false
    t.string "status", default: "pending", null: false
    t.string "sender"
    t.jsonb "extracted_data", default: {}
    t.text "error_message"
    t.datetime "processed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_processing_logs_on_created_at"
    t.index ["processed_at"], name: "index_processing_logs_on_processed_at"
    t.index ["sender"], name: "index_processing_logs_on_sender"
    t.index ["status"], name: "index_processing_logs_on_status"
  end

  add_foreign_key "email_files", "customers"
  add_foreign_key "email_files", "processing_logs"
end
