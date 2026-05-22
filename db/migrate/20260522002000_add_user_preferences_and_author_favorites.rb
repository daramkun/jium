class AddUserPreferencesAndAuthorFavorites < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :preferred_locale, :string

    create_table :author_favorites do |t|
      t.references :user, null: false, foreign_key: true
      t.references :author, null: false, foreign_key: { to_table: :users }
      t.timestamps
    end

    add_index :author_favorites, [ :user_id, :author_id ], unique: true
  end
end
