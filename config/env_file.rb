module EnvFile
  module_function

  def load(path = File.expand_path("../.env", __dir__))
    return unless File.file?(path)

    File.foreach(path) do |line|
      key, value = parse_line(line)
      ENV[key] = value if key.present? && !ENV.key?(key)
    end
  end

  def parse_line(line)
    stripped = line.to_s.strip
    return [ nil, nil ] if stripped.blank? || stripped.start_with?("#")

    key, value = stripped.split("=", 2)
    return [ nil, nil ] if value.nil?

    key = key.strip
    value = value.strip
    value = value[1...-1] if quoted?(value)

    [ key, value ]
  end

  def quoted?(value)
    value.length >= 2 &&
      ((value.start_with?('"') && value.end_with?('"')) || (value.start_with?("'") && value.end_with?("'")))
  end
end
