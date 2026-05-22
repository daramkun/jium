class RemoveTitleFromPages < ActiveRecord::Migration[8.1]
  def change
    remove_column :pages, :title, :string, null: false
  end
end
