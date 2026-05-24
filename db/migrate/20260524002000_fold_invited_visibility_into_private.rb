class FoldInvitedVisibilityIntoPrivate < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL.squish
      UPDATE works
      SET visibility = 0
      WHERE visibility = 2
    SQL
  end

  def down
    # Existing invitation records retain access metadata, but the old visibility
    # state cannot be reconstructed reliably after it is folded into private.
  end
end
