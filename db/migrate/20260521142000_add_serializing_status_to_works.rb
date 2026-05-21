class AddSerializingStatusToWorks < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL.squish
      UPDATE works
      SET status = status + 1
      WHERE status >= 1
    SQL
  end

  def down
    execute <<~SQL.squish
      UPDATE works
      SET status = status - 1
      WHERE status >= 2
    SQL
  end
end
