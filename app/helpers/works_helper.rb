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

  def render_content_block(block, include_fingerprint: false)
    fingerprint = include_fingerprint ? reader_fingerprint_span : nil

    case block.block_type
    when "paragraph"
      tag.p(safe_join([ safe_inline_text(block.body), fingerprint ].compact), class: "reader-block reader-block--paragraph")
    when "quote"
      tag.blockquote(safe_join([ safe_inline_text(block.body), fingerprint ].compact), class: "reader-block reader-block--quote")
    when "separator"
      tag.hr(class: "reader-block reader-block--separator")
    when "table"
      render_table_block(block, fingerprint:)
    when "image"
      render_image_block(block, fingerprint:)
    end
  end

  def safe_inline_text(value)
    sanitize(value.to_s, tags: %w[strong em b i br], attributes: [])
  end

  def render_table_block(block, fingerprint: nil)
    rows = block.metadata.fetch("rows", block.body.to_s).to_s.lines.map { |line| line.strip.split("|") }
    tag.table(class: "reader-block reader-block--table") do
      table_rows = rows.map do |row|
        tag.tr { safe_join(row.map { |cell| tag.td(sanitize(cell.strip, tags: [], attributes: [])) }) }
      end
      table_rows << tag.caption(fingerprint, class: "reader-fingerprint") if fingerprint.present?
      safe_join(table_rows)
    end
  end

  def render_image_block(block, fingerprint: nil)
    image = block.image_attachment
    image_node = image.present? ? image_tag(image_attachment_path(image), alt: strip_tags(block.body.to_s)) : nil
    caption = block.body.present? ? tag.figcaption(safe_inline_text(block.body)) : nil

    tag.figure(safe_join([ image_node, caption, fingerprint ].compact), class: "reader-block reader-block--image")
  end

  def reader_page_attributes(work, data: {})
    locked = !work.allow_reader_interactions?
    attributes = {
      class: [ "reader-page", ("reader-page--locked" if locked) ].compact.join(" "),
      data:
    }
    return attributes unless locked

    attributes.merge(
      oncopy: "return false",
      oncut: "return false",
      ondragstart: "return false",
      oncontextmenu: "return false"
    )
  end

  def reader_fingerprint_span
    tag.span(reader_fingerprint_value, class: "reader-fingerprint", aria: { hidden: "true" })
  end

  def reader_fingerprint_value
    source = [ current_user&.id || "guest", session.id, request.remote_ip ].join(":")
    Digest::SHA256.hexdigest(source).first(16)
  end

  def reader_watermark_label
    return "#{current_user.display_name} / #{current_user.email}" if authenticated?

    "Guest / #{session.id.to_s.last(8)}"
  end

  def work_entry_path(work)
    return work_page_path(work, work.primary_page) if work.short_form? && work.primary_page.present?

    work_path(work)
  end

  def work_title_with_visibility(work)
    icon = work_visibility_icon(work)
    return work.title if icon.blank?

    safe_join([ work.title, tag.span(icon, class: "work-visibility-icon", aria: { label: work_visibility_label(work) }) ], " ")
  end

  def work_cover(work, variant: :thumbnail)
    class_name = "work-cover work-cover--#{variant}"
    if work.cover_image_attachment.present?
      image_tag(image_attachment_path(work.cover_image_attachment), alt: "", class: class_name)
    else
      tag.div(class: "#{class_name} work-cover--placeholder", aria: { hidden: "true" }) do
        tag.span(work.title.to_s.first&.upcase || "J")
      end
    end
  end

  def work_visibility_icon(work)
    return "" if work.public_visibility?

    work.share_invitations.accepted.exists? ? "🔐" : "🔒"
  end

  def work_visibility_label(work)
    return "공개" if work.public_visibility?

    work.share_invitations.accepted.exists? ? "비공개, 초대 있음" : "비공개"
  end

  def work_favorite_button(work, favorite_work_ids:)
    return if !authenticated? || work.user == current_user

    if favorite_work_ids.include?(work.id)
      button_to "찜 해제", work_favorite_path(work), method: :delete, class: "button button--ghost"
    else
      button_to "찜", work_favorite_path(work), class: "button button--primary"
    end
  end

  def recommendation_button(recommendable, recommendation_path:, recommended:)
    count = number_with_delimiter(recommendable.recommendations_count)
    label = "추천 #{count}"
    return tag.span(label, class: "recommendation-count") unless authenticated? && recommendable_owner(recommendable) != current_user

    if recommended
      button_to "추천 취소 #{count}", recommendation_path, method: :delete, class: "button button--ghost"
    else
      button_to label, recommendation_path, class: "button button--primary"
    end
  end

  def page_views_label(page)
    "조회 #{number_with_delimiter(page.views_count)}"
  end

  def recommended?(recommendable)
    authenticated? && current_user.recommendations.exists?(recommendable:)
  end

  def recommendable_owner(recommendable)
    case recommendable
    when User
      recommendable
    when Work
      recommendable.user
    when Page
      recommendable.work.user
    end
  end
end
