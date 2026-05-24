class AddSuspensionFieldsToUsersAndWorks < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :suspension_status, :integer, null: false, default: 0
    add_column :users, :suspension_reason, :text
    add_column :users, :suspended_until, :datetime
    add_index :users, :suspension_status

    add_column :works, :suspension_status, :integer, null: false, default: 0
    add_column :works, :suspension_reason, :text
    add_column :works, :suspended_until, :datetime
    add_index :works, :suspension_status
  end
end
