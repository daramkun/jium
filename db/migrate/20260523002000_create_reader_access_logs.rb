class CreateReaderAccessLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :reader_access_logs do |t|
      t.references :user, foreign_key: true
      t.references :work, null: false, foreign_key: true
      t.references :page, foreign_key: true
      t.string :ip_address
      t.string :user_agent
      t.datetime :accessed_at, null: false

      t.timestamps
    end

    add_index :reader_access_logs, :accessed_at
  end
end
