class CreateWorkDomainModels < ActiveRecord::Migration[8.1]
  def change
    create_table :works do |t|
      t.references :user, null: false, foreign_key: true
      t.bigint :cover_image_attachment_id
      t.string :title, null: false
      t.integer :work_type, null: false, default: 0
      t.integer :visibility, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.integer :current_revision_number, null: false, default: 0
      t.datetime :published_at

      t.timestamps
    end

    create_table :chapters do |t|
      t.references :work, null: false, foreign_key: true
      t.string :title, null: false
      t.integer :position, null: false

      t.timestamps
    end

    add_index :chapters, [ :work_id, :position ], unique: true

    create_table :pages do |t|
      t.references :work, null: false, foreign_key: true
      t.references :chapter, foreign_key: true
      t.string :title, null: false
      t.integer :position, null: false

      t.timestamps
    end

    add_index :pages, [ :work_id, :chapter_id, :position ], unique: true

    create_table :content_blocks do |t|
      t.references :page, null: false, foreign_key: true
      t.integer :block_type, null: false, default: 0
      t.integer :position, null: false
      t.text :body
      t.json :metadata, null: false

      t.timestamps
    end

    add_index :content_blocks, [ :page_id, :position ], unique: true

    create_table :tags do |t|
      t.string :name, null: false
      t.string :normalized_name, null: false

      t.timestamps
    end

    add_index :tags, :normalized_name, unique: true

    create_table :work_tags do |t|
      t.references :work, null: false, foreign_key: true
      t.references :tag, null: false, foreign_key: true

      t.timestamps
    end

    add_index :work_tags, [ :work_id, :tag_id ], unique: true

    create_table :work_revisions do |t|
      t.references :work, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :revision_number, null: false
      t.string :summary, null: false
      t.json :snapshot, null: false
      t.json :changed_fields, null: false

      t.timestamps
    end

    add_index :work_revisions, [ :work_id, :revision_number ], unique: true

    create_table :image_attachments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :work, foreign_key: true
      t.references :content_block, foreign_key: true
      t.integer :purpose, null: false, default: 0
      t.integer :storage_provider, null: false, default: 0
      t.string :storage_key, null: false
      t.string :filename, null: false
      t.string :content_type, null: false
      t.integer :byte_size, null: false
      t.string :original_content_type, null: false
      t.integer :original_byte_size, null: false
      t.string :encoded_content_type
      t.integer :encoding_status, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.datetime :deleted_at
      t.datetime :purged_at

      t.timestamps
    end

    add_index :image_attachments, :storage_key, unique: true
    add_foreign_key :works, :image_attachments, column: :cover_image_attachment_id
    add_index :works, :cover_image_attachment_id

    create_table :share_invitations do |t|
      t.references :work, null: false, foreign_key: true
      t.references :inviter, null: false, foreign_key: { to_table: :users }
      t.references :invitee, null: false, foreign_key: { to_table: :users }
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :share_invitations, [ :work_id, :invitee_id ], unique: true
  end
end
