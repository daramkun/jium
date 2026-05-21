# frozen_string_literal: true

module DatabaseConfig
  module_function

  def adapter
    present(ENV["JIUM_DATABASE_ADAPTER"]) || "sqlite"
  end

  def url_for(environment:, role: "primary")
    present(ENV["JIUM_DATABASE_URL"]) || default_sqlite_url(environment:, role:)
  end

  def default_sqlite_url(environment:, role:)
    suffix = role == "primary" ? "" : "_#{role}"

    "sqlite3:storage/#{environment}#{suffix}.sqlite3"
  end

  def present(value)
    value unless value.nil? || value.empty?
  end
end
