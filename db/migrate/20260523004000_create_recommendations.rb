class CreateRecommendations < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :recommendations_count, :integer, null: false, default: 0
    add_column :works, :recommendations_count, :integer, null: false, default: 0
    add_column :pages, :recommendations_count, :integer, null: false, default: 0

    create_table :recommendations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :recommendable, polymorphic: true, null: false
      t.timestamps
    end

    add_index :recommendations,
      [ :user_id, :recommendable_type, :recommendable_id ],
      unique: true,
      name: "index_recommendations_on_user_and_target"
  end
end
