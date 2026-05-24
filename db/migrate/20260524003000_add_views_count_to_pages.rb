class AddViewsCountToPages < ActiveRecord::Migration[8.1]
  def change
    add_column :pages, :views_count, :integer, null: false, default: 0
  end
end
