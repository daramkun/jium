module WorksHelper
  def render_content_block(block)
    case block.block_type
    when "paragraph"
      tag.p(safe_inline_text(block.body), class: "reader-block reader-block--paragraph")
    when "quote"
      tag.blockquote(safe_inline_text(block.body), class: "reader-block reader-block--quote")
    when "separator"
      tag.hr(class: "reader-block reader-block--separator")
    when "table"
      render_table_block(block)
    when "image"
      tag.figure(tag.figcaption(safe_inline_text(block.body)), class: "reader-block reader-block--image")
    end
  end

  def safe_inline_text(value)
    sanitize(value.to_s, tags: %w[strong em b i br], attributes: [])
  end

  def render_table_block(block)
    rows = block.metadata.fetch("rows", block.body.to_s).to_s.lines.map { |line| line.strip.split("|") }
    tag.table(class: "reader-block reader-block--table") do
      safe_join(rows.map do |row|
        tag.tr { safe_join(row.map { |cell| tag.td(sanitize(cell.strip, tags: [], attributes: [])) }) }
      end)
    end
  end
end
