class RequirePagesToBelongToChapters < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL.squish
      INSERT INTO chapters (work_id, title, position, created_at, updated_at)
      SELECT works.id, '단문', COALESCE(MAX(chapters.position), 0) + 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
      FROM works
      LEFT JOIN chapters ON chapters.work_id = works.id
      WHERE works.id IN (SELECT DISTINCT work_id FROM pages WHERE chapter_id IS NULL)
      GROUP BY works.id
    SQL

    execute <<~SQL.squish
      UPDATE pages
      SET chapter_id = (
        SELECT chapters.id
        FROM chapters
        WHERE chapters.work_id = pages.work_id
        ORDER BY chapters.position DESC, chapters.id DESC
        LIMIT 1
      )
      WHERE chapter_id IS NULL
    SQL

    change_column_null :pages, :chapter_id, false
  end

  def down
    change_column_null :pages, :chapter_id, true
  end
end
