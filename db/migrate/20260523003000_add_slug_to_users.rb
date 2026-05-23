class AddSlugToUsers < ActiveRecord::Migration[8.1]
  RESERVED_SLUGS = %w[
    admin authors explore image_attachments reader registration session settings up work_favorites works
  ].freeze

  class MigrationUser < ActiveRecord::Base
    self.table_name = "users"
  end

  def up
    add_column :users, :slug, :string

    MigrationUser.reset_column_information
    used_slugs = []
    MigrationUser.order(:id).find_each do |user|
      base_slug = slug_base(user.email)
      slug = unique_slug(base_slug, used_slugs)
      used_slugs << slug
      user.update_columns(slug:)
    end

    change_column_null :users, :slug, false
    add_index :users, :slug, unique: true
  end

  def down
    remove_index :users, :slug
    remove_column :users, :slug
  end

  private

  def slug_base(email)
    email.to_s.split("@").first.to_s.downcase.gsub(/[^a-z0-9_-]+/, "-").gsub(/\A-+|-+\z/, "").presence || "user"
  end

  def unique_slug(base_slug, used_slugs)
    slug = RESERVED_SLUGS.include?(base_slug) ? "#{base_slug}-user" : base_slug
    suffix = 2

    while used_slugs.include?(slug)
      slug = "#{base_slug}-#{suffix}"
      suffix += 1
    end

    slug
  end
end
