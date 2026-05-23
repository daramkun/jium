class AddReaderInteractionSettingToWorks < ActiveRecord::Migration[8.1]
  def change
    add_column :works, :allow_reader_interactions, :boolean, null: false, default: false
  end
end
