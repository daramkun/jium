module WorksHelper
  def enum_options_for(model_class, enum_name)
    model_class.public_send(enum_name.to_s.pluralize).keys.map do |value|
      [ enum_label(model_class, enum_name, value), value ]
    end
  end

  def enum_label(record_or_class, enum_name, value)
    model_class = record_or_class.is_a?(Class) ? record_or_class : record_or_class.class
    enum_key = enum_name.to_s.pluralize

    t(
      "activerecord.attributes.#{model_class.model_name.i18n_key}.#{enum_key}.#{value}",
      default: value.to_s.humanize
    )
  end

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
      render_image_block(block)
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

  def render_image_block(block)
    image = block.image_attachment
    image_node = image.present? ? image_tag(image_attachment_path(image), alt: strip_tags(block.body.to_s)) : nil
    caption = block.body.present? ? tag.figcaption(safe_inline_text(block.body)) : nil

    tag.figure(safe_join([ image_node, caption ].compact), class: "reader-block reader-block--image")
  end

  def work_entry_path(work)
    return work_page_path(work, work.primary_page) if work.short_form? && work.primary_page.present?

    work_path(work)
  end

  def work_favorite_button(work, favorite_work_ids:)
    return if !authenticated? || work.user == current_user

    if favorite_work_ids.include?(work.id)
      button_to "찜 해제", work_favorite_path(work), method: :delete, class: "button button--ghost"
    else
      button_to "찜", work_favorite_path(work), class: "button button--primary"
    end
  end
end
