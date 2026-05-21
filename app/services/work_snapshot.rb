class WorkSnapshot
  def self.build(work)
    {
      title: work.title,
      work_type: work.work_type,
      visibility: work.visibility,
      status: work.status,
      cover_image_attachment_id: work.cover_image_attachment_id,
      tags: work.tags.order(:normalized_name).pluck(:name),
      chapters: work.chapters.order(:position).map { |chapter| chapter_snapshot(chapter) },
      pages: work.pages.where(chapter_id: nil).order(:position).map { |page| page_snapshot(page) }
    }
  end

  def self.chapter_snapshot(chapter)
    {
      id: chapter.id,
      title: chapter.title,
      position: chapter.position,
      pages: chapter.pages.order(:position).map { |page| page_snapshot(page) }
    }
  end

  def self.page_snapshot(page)
    {
      id: page.id,
      title: page.title,
      position: page.position,
      blocks: page.content_blocks.order(:position).map do |block|
        {
          id: block.id,
          block_type: block.block_type,
          position: block.position,
          body: block.body,
          metadata: block.metadata
        }
      end
    }
  end
end
