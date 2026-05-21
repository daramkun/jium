class WorkInitializer
  def self.ensure_default_structure!(work)
    return if work.novel? || work.pages.exists?

    page = work.pages.create!(title: "본문", position: 1)
    page.content_blocks.create!(block_type: :paragraph, position: 1, body: "")
  end
end
