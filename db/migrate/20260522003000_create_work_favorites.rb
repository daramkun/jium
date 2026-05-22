class CreateWorkFavorites < ActiveRecord::Migration[8.1]
  def change
    create_table :work_favorites do |t|
      t.references :user, null: false, foreign_key: true
      t.references :work, null: false, foreign_key: true
      t.timestamps
    end

    add_index :work_favorites, [ :user_id, :work_id ], unique: true
  end
end
