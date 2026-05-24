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

ActiveRecord::Schema[8.1].define(version: 2026_05_24_005000) do
  create_table "author_favorites", force: :cascade do |t|
    t.integer "author_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["author_id"], name: "index_author_favorites_on_author_id"
    t.index ["user_id", "author_id"], name: "index_author_favorites_on_user_id_and_author_id", unique: true
    t.index ["user_id"], name: "index_author_favorites_on_user_id"
  end

  create_table "chapters", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.integer "position", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.integer "work_id", null: false
    t.index ["deleted_at"], name: "index_chapters_on_deleted_at"
    t.index ["work_id", "position"], name: "index_chapters_on_work_id_and_position", unique: true, where: "deleted_at IS NULL"
    t.index ["work_id"], name: "index_chapters_on_work_id"
  end

  create_table "content_blocks", force: :cascade do |t|
    t.integer "block_type", default: 0, null: false
    t.text "body"
    t.datetime "created_at", null: false
    t.json "metadata", null: false
    t.integer "page_id", null: false
    t.integer "position", null: false
    t.datetime "updated_at", null: false
    t.index ["page_id", "position"], name: "index_content_blocks_on_page_id_and_position", unique: true
    t.index ["page_id"], name: "index_content_blocks_on_page_id"
  end

  create_table "image_attachments", force: :cascade do |t|
    t.integer "byte_size", null: false
    t.integer "content_block_id"
    t.string "content_type", null: false
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.string "encoded_content_type"
    t.integer "encoding_status", default: 0, null: false
    t.string "filename", null: false
    t.integer "original_byte_size", null: false
    t.string "original_content_type", null: false
    t.datetime "purged_at"
    t.integer "purpose", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.string "storage_key", null: false
    t.integer "storage_provider", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "work_id"
    t.index ["content_block_id"], name: "index_image_attachments_on_content_block_id"
    t.index ["storage_key"], name: "index_image_attachments_on_storage_key", unique: true
    t.index ["user_id"], name: "index_image_attachments_on_user_id"
    t.index ["work_id"], name: "index_image_attachments_on_work_id"
  end

  create_table "page_views", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address", null: false
    t.integer "page_id", null: false
    t.datetime "updated_at", null: false
    t.datetime "viewed_at", null: false
    t.index ["page_id", "ip_address"], name: "index_page_views_on_page_id_and_ip_address", unique: true
    t.index ["page_id"], name: "index_page_views_on_page_id"
  end

  create_table "pages", force: :cascade do |t|
    t.integer "chapter_id", null: false
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.integer "position", null: false
    t.integer "recommendations_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "views_count", default: 0, null: false
    t.integer "work_id", null: false
    t.index ["chapter_id"], name: "index_pages_on_chapter_id"
    t.index ["deleted_at"], name: "index_pages_on_deleted_at"
    t.index ["work_id", "chapter_id", "position"], name: "index_pages_on_work_id_and_chapter_id_and_position", unique: true, where: "deleted_at IS NULL"
    t.index ["work_id"], name: "index_pages_on_work_id"
  end

  create_table "reader_access_logs", force: :cascade do |t|
    t.datetime "accessed_at", null: false
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.integer "page_id"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.integer "user_id"
    t.integer "work_id", null: false
    t.index ["accessed_at"], name: "index_reader_access_logs_on_accessed_at"
    t.index ["page_id"], name: "index_reader_access_logs_on_page_id"
    t.index ["user_id"], name: "index_reader_access_logs_on_user_id"
    t.index ["work_id"], name: "index_reader_access_logs_on_work_id"
  end

  create_table "recommendations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "recommendable_id", null: false
    t.string "recommendable_type", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["recommendable_type", "recommendable_id"], name: "index_recommendations_on_recommendable"
    t.index ["user_id", "recommendable_type", "recommendable_id"], name: "index_recommendations_on_user_and_target", unique: true
    t.index ["user_id"], name: "index_recommendations_on_user_id"
  end

  create_table "share_invitations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "invitee_id", null: false
    t.integer "inviter_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "work_id", null: false
    t.index ["invitee_id"], name: "index_share_invitations_on_invitee_id"
    t.index ["inviter_id"], name: "index_share_invitations_on_inviter_id"
    t.index ["work_id", "invitee_id"], name: "index_share_invitations_on_work_id_and_invitee_id", unique: true
    t.index ["work_id"], name: "index_share_invitations_on_work_id"
  end

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "normalized_name", null: false
    t.datetime "updated_at", null: false
    t.index ["normalized_name"], name: "index_tags_on_normalized_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "display_name", null: false
    t.string "email", null: false
    t.string "password_digest"
    t.string "preferred_locale"
    t.string "preferred_theme", default: "system", null: false
    t.string "provider"
    t.string "provider_uid"
    t.integer "recommendations_count", default: 0, null: false
    t.integer "role", default: 0, null: false
    t.string "slug", null: false
    t.datetime "suspended_until"
    t.text "suspension_reason"
    t.integer "suspension_status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["provider", "provider_uid"], name: "index_users_on_provider_and_provider_uid", unique: true
    t.index ["slug"], name: "index_users_on_slug", unique: true
    t.index ["suspension_status"], name: "index_users_on_suspension_status"
  end

  create_table "work_favorites", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "work_id", null: false
    t.index ["user_id", "work_id"], name: "index_work_favorites_on_user_id_and_work_id", unique: true
    t.index ["user_id"], name: "index_work_favorites_on_user_id"
    t.index ["work_id"], name: "index_work_favorites_on_work_id"
  end

  create_table "work_revisions", force: :cascade do |t|
    t.json "changed_fields", null: false
    t.datetime "created_at", null: false
    t.integer "revision_number", null: false
    t.json "snapshot", null: false
    t.string "summary", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "work_id", null: false
    t.index ["user_id"], name: "index_work_revisions_on_user_id"
    t.index ["work_id", "revision_number"], name: "index_work_revisions_on_work_id_and_revision_number", unique: true
    t.index ["work_id"], name: "index_work_revisions_on_work_id"
  end

  create_table "work_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "tag_id", null: false
    t.datetime "updated_at", null: false
    t.integer "work_id", null: false
    t.index ["tag_id"], name: "index_work_tags_on_tag_id"
    t.index ["work_id", "tag_id"], name: "index_work_tags_on_work_id_and_tag_id", unique: true
    t.index ["work_id"], name: "index_work_tags_on_work_id"
  end

  create_table "works", force: :cascade do |t|
    t.boolean "allow_reader_interactions", default: false, null: false
    t.bigint "cover_image_attachment_id"
    t.datetime "created_at", null: false
    t.integer "current_revision_number", default: 0, null: false
    t.datetime "deleted_at"
    t.text "description"
    t.datetime "published_at"
    t.integer "recommendations_count", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "suspended_until"
    t.text "suspension_reason"
    t.integer "suspension_status", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "visibility", default: 0, null: false
    t.integer "work_type", default: 0, null: false
    t.index ["cover_image_attachment_id"], name: "index_works_on_cover_image_attachment_id"
    t.index ["deleted_at"], name: "index_works_on_deleted_at"
    t.index ["suspension_status"], name: "index_works_on_suspension_status"
    t.index ["user_id"], name: "index_works_on_user_id"
  end

  add_foreign_key "author_favorites", "users"
  add_foreign_key "author_favorites", "users", column: "author_id"
  add_foreign_key "chapters", "works"
  add_foreign_key "content_blocks", "pages"
  add_foreign_key "image_attachments", "content_blocks"
  add_foreign_key "image_attachments", "users"
  add_foreign_key "image_attachments", "works"
  add_foreign_key "page_views", "pages"
  add_foreign_key "pages", "chapters"
  add_foreign_key "pages", "works"
  add_foreign_key "reader_access_logs", "pages"
  add_foreign_key "reader_access_logs", "users"
  add_foreign_key "reader_access_logs", "works"
  add_foreign_key "recommendations", "users"
  add_foreign_key "share_invitations", "users", column: "invitee_id"
  add_foreign_key "share_invitations", "users", column: "inviter_id"
  add_foreign_key "share_invitations", "works"
  add_foreign_key "work_favorites", "users"
  add_foreign_key "work_favorites", "works"
  add_foreign_key "work_revisions", "users"
  add_foreign_key "work_revisions", "works"
  add_foreign_key "work_tags", "tags"
  add_foreign_key "work_tags", "works"
  add_foreign_key "works", "image_attachments", column: "cover_image_attachment_id"
  add_foreign_key "works", "users"
end
