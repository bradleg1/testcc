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

ActiveRecord::Schema[8.1].define(version: 2025_11_04_185741) do
  create_table "companies", force: :cascade do |t|
    t.boolean "active"
    t.integer "corporate_group_id", null: false
    t.datetime "created_at", null: false
    t.string "name"
    t.text "settings"
    t.string "slug"
    t.datetime "updated_at", null: false
    t.index ["corporate_group_id"], name: "index_companies_on_corporate_group_id"
  end

  create_table "corporate_groups", force: :cascade do |t|
    t.boolean "active"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "inventory_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "last_count_date"
    t.decimal "minimum_quantity"
    t.text "notes"
    t.integer "product_id", null: false
    t.decimal "quantity"
    t.decimal "reorder_point"
    t.datetime "updated_at", null: false
    t.integer "venue_id", null: false
    t.index ["product_id"], name: "index_inventory_items_on_product_id"
    t.index ["venue_id"], name: "index_inventory_items_on_venue_id"
  end

  create_table "invoice_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description"
    t.integer "invoice_id", null: false
    t.integer "product_id", null: false
    t.decimal "quantity"
    t.decimal "tax_amount"
    t.decimal "total_amount"
    t.decimal "unit_price"
    t.datetime "updated_at", null: false
    t.index ["invoice_id"], name: "index_invoice_items_on_invoice_id"
    t.index ["product_id"], name: "index_invoice_items_on_product_id"
  end

  create_table "invoice_receipts", force: :cascade do |t|
    t.text "attachments"
    t.datetime "created_at", null: false
    t.integer "invoice_id", null: false
    t.text "notes"
    t.integer "received_by_id", null: false
    t.date "received_date"
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["invoice_id"], name: "index_invoice_receipts_on_invoice_id"
    t.index ["received_by_id"], name: "index_invoice_receipts_on_received_by_id"
  end

  create_table "invoices", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "due_date"
    t.date "invoice_date"
    t.string "invoice_number"
    t.text "notes"
    t.string "status"
    t.decimal "subtotal"
    t.integer "supplier_id", null: false
    t.decimal "tax_amount"
    t.decimal "total_amount"
    t.datetime "updated_at", null: false
    t.integer "venue_id", null: false
    t.index ["supplier_id"], name: "index_invoices_on_supplier_id"
    t.index ["venue_id"], name: "index_invoices_on_venue_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "message"
    t.integer "notifiable_id", null: false
    t.string "notifiable_type", null: false
    t.string "notification_type"
    t.boolean "read"
    t.datetime "sent_at"
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["notifiable_type", "notifiable_id"], name: "index_notifications_on_notifiable"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "order_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description"
    t.integer "order_id", null: false
    t.integer "product_id", null: false
    t.decimal "quantity"
    t.decimal "total_amount"
    t.decimal "unit_price"
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
  end

  create_table "orders", force: :cascade do |t|
    t.boolean "auto_generated"
    t.datetime "created_at", null: false
    t.date "expected_delivery_date"
    t.text "notes"
    t.date "order_date"
    t.string "order_number"
    t.string "status"
    t.decimal "subtotal"
    t.integer "supplier_id", null: false
    t.decimal "tax_amount"
    t.decimal "total_amount"
    t.datetime "updated_at", null: false
    t.integer "venue_id", null: false
    t.index ["supplier_id"], name: "index_orders_on_supplier_id"
    t.index ["venue_id"], name: "index_orders_on_venue_id"
  end

  create_table "price_changes", force: :cascade do |t|
    t.decimal "change_percentage"
    t.datetime "created_at", null: false
    t.date "effective_date"
    t.decimal "new_price"
    t.boolean "notification_threshold_exceeded"
    t.boolean "notified"
    t.decimal "old_price"
    t.integer "product_id", null: false
    t.datetime "updated_at", null: false
    t.integer "venue_id", null: false
    t.index ["product_id"], name: "index_price_changes_on_product_id"
    t.index ["venue_id"], name: "index_price_changes_on_venue_id"
  end

  create_table "products", force: :cascade do |t|
    t.boolean "active"
    t.string "category"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.string "sku"
    t.integer "supplier_id", null: false
    t.string "unit_of_measure"
    t.decimal "unit_price"
    t.datetime "updated_at", null: false
    t.index ["supplier_id"], name: "index_products_on_supplier_id"
  end

  create_table "suppliers", force: :cascade do |t|
    t.boolean "active"
    t.text "address"
    t.string "contact_name"
    t.datetime "created_at", null: false
    t.string "email"
    t.string "name"
    t.string "payment_terms"
    t.string "phone"
    t.string "tax_id"
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.boolean "active", default: true
    t.integer "company_id", null: false
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "first_name"
    t.string "last_name"
    t.text "permissions"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "role", default: "user"
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_users_on_company_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  create_table "venue_suppliers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "notes"
    t.boolean "primary_contact"
    t.integer "supplier_id", null: false
    t.datetime "updated_at", null: false
    t.integer "venue_id", null: false
    t.index ["supplier_id"], name: "index_venue_suppliers_on_supplier_id"
    t.index ["venue_id"], name: "index_venue_suppliers_on_venue_id"
  end

  create_table "venues", force: :cascade do |t|
    t.boolean "active"
    t.text "address"
    t.integer "company_id", null: false
    t.datetime "created_at", null: false
    t.string "email"
    t.string "name"
    t.string "phone"
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_venues_on_company_id"
  end

  add_foreign_key "companies", "corporate_groups"
  add_foreign_key "inventory_items", "products"
  add_foreign_key "inventory_items", "venues"
  add_foreign_key "invoice_items", "invoices"
  add_foreign_key "invoice_items", "products"
  add_foreign_key "invoice_receipts", "invoices"
  add_foreign_key "invoice_receipts", "received_bies"
  add_foreign_key "invoices", "suppliers"
  add_foreign_key "invoices", "venues"
  add_foreign_key "notifications", "users"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "products"
  add_foreign_key "orders", "suppliers"
  add_foreign_key "orders", "venues"
  add_foreign_key "price_changes", "products"
  add_foreign_key "price_changes", "venues"
  add_foreign_key "products", "suppliers"
  add_foreign_key "users", "companies"
  add_foreign_key "venue_suppliers", "suppliers"
  add_foreign_key "venue_suppliers", "venues"
  add_foreign_key "venues", "companies"
end
