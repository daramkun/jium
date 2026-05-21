class TagList
  def self.apply(work, tag_names)
    normalized_names = tag_names.to_s.split(",").map { |name| Tag.normalize_name(name) }.reject(&:blank?).uniq
    tags = normalized_names.map { |name| Tag.find_or_create_by!(normalized_name: name) { |tag| tag.name = name } }

    work.tags = tags
  end
end
