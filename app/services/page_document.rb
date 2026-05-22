class PageDocument
  INLINE_TAGS = %w[strong em b i br].freeze
  DOCUMENT_TAGS = (INLINE_TAGS + %w[p div blockquote hr table tbody tr td figure figcaption img]).freeze
  DOCUMENT_ATTRIBUTES = %w[data-image-attachment-id src alt contenteditable].freeze

  def self.to_html(page)
    page.content_blocks.includes(:image_attachment).order(:position).map do |block|
      case block.block_type
      when "paragraph"
        "<p>#{sanitize_inline(block.body)}</p>"
      when "quote"
        "<blockquote>#{sanitize_inline(block.body)}</blockquote>"
      when "separator"
        "<hr>"
      when "table"
        table_to_html(block)
      when "image"
        image_to_html(block)
      end
    end.compact.join("\n")
  end

  def self.apply!(page:, html:, user:, image_upload: nil)
    fragment = sanitized_fragment(html)
    retained_image_ids = fragment.css("figure[data-image-attachment-id]").filter_map { |node| node["data-image-attachment-id"].to_i.presence }

    page.content_blocks.includes(:image_attachment).find_each do |block|
      attachment = block.image_attachment
      attachment.mark_pending_delete! if attachment.present? && retained_image_ids.exclude?(attachment.id)
    end

    page.content_blocks.destroy_all

    position = 1
    fragment.children.each do |node|
      block = block_from_node(page, node, position)
      position += 1 if block.present?
    end

    if image_upload.present?
      block = page.content_blocks.create!(block_type: :image, position:, body: "")
      ImageAttachmentCreator.create_body!(user:, work: page.work, content_block: block, upload: image_upload)
    end
  end

  def self.sanitize_document(value)
    ActionController::Base.helpers.sanitize(value.to_s, tags: DOCUMENT_TAGS, attributes: DOCUMENT_ATTRIBUTES)
  end

  def self.sanitize_inline(value)
    ActionController::Base.helpers.sanitize(value.to_s, tags: INLINE_TAGS, attributes: [])
  end

  def self.sanitized_fragment(html)
    Nokogiri::HTML5.fragment(sanitize_document(html))
  end

  def self.block_from_node(page, node, position)
    return if node.text? && node.text.strip.blank?

    if node.text?
      return page.content_blocks.create!(block_type: :paragraph, position:, body: sanitize_inline(node.text))
    end

    case node.name
    when "p", "div"
      body = sanitize_inline(node.inner_html)
      return if body.blank?

      page.content_blocks.create!(block_type: :paragraph, position:, body:)
    when "blockquote"
      body = sanitize_inline(node.inner_html)
      return if body.blank?

      page.content_blocks.create!(block_type: :quote, position:, body:)
    when "hr"
      page.content_blocks.create!(block_type: :separator, position:, body: "")
    when "table"
      page.content_blocks.create!(block_type: :table, position:, body: table_to_text(node))
    when "figure"
      image_id = node["data-image-attachment-id"].to_i
      attachment = page.work.image_attachments.active.find_by(id: image_id)
      caption = sanitize_inline(node.at_css("figcaption")&.inner_html.to_s)
      block = page.content_blocks.create!(block_type: :image, position:, body: caption)
      attachment&.update!(content_block: block)
      block
    end
  end

  def self.table_to_text(node)
    node.css("tr").map do |row|
      row.css("td").map { |cell| cell.text.strip }.join("|")
    end.join("\n")
  end

  def self.table_to_html(block)
    rows = block.metadata.fetch("rows", block.body.to_s).to_s.lines.map { |line| line.strip.split("|") }
    cells = rows.map do |row|
      "<tr>#{row.map { |cell| "<td>#{ERB::Util.html_escape(cell.strip)}</td>" }.join}</tr>"
    end.join
    "<table>#{cells}</table>"
  end

  def self.image_to_html(block)
    attachment = block.image_attachment
    return if attachment.blank?

    caption = block.body.present? ? "<figcaption>#{sanitize_inline(block.body)}</figcaption>" : ""
    src = Rails.application.routes.url_helpers.image_attachment_path(attachment)
    %(<figure data-image-attachment-id="#{attachment.id}" contenteditable="false"><img src="#{src}" alt="">#{caption}</figure>)
  end
end
