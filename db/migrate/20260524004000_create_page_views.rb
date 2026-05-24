class CreatePageViews < ActiveRecord::Migration[8.1]
  def change
    create_table :page_views do |t|
      t.references :page, null: false, foreign_key: true
      t.string :ip_address, null: false
      t.datetime :viewed_at, null: false

      t.timestamps
    end

    add_index :page_views, [ :page_id, :ip_address ], unique: true
  end
end
