class AddSoftDeleteToWorkHierarchy < ActiveRecord::Migration[8.1]
  def change
    add_column :works, :deleted_at, :datetime
    add_column :chapters, :deleted_at, :datetime
    add_column :pages, :deleted_at, :datetime

    add_index :works, :deleted_at
    add_index :chapters, :deleted_at
    add_index :pages, :deleted_at

    remove_index :chapters, [ :work_id, :position ]
    if connection.supports_partial_index?
      add_index :chapters, [ :work_id, :position ], unique: true, where: "deleted_at IS NULL"
    else
      add_index :chapters, [ :work_id, :position ]
    end

    remove_index :pages, [ :work_id, :chapter_id, :position ]
    if connection.supports_partial_index?
      add_index :pages, [ :work_id, :chapter_id, :position ], unique: true, where: "deleted_at IS NULL"
    else
      add_index :pages, [ :work_id, :chapter_id, :position ]
    end
  end
end
