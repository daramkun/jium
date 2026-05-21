class WorkInitializer
  def self.ensure_default_structure!(work)
    return if work.novel?

    chapter = work.chapters.order(:position).first_or_create!(title: "단문", position: 1)
    page = chapter.pages.order(:position).first
    page ||= work.pages.create!(chapter:, title: "본문", position: 1)
    return if page.content_blocks.exists?

    page.content_blocks.create!(block_type: :paragraph, position: 1, body: "")
  end
end
