class Admin::SettingsController < ApplicationController
  before_action :require_authentication
  before_action :require_admin

  def show
    @settings = {
      database_url: ENV["JIUM_DATABASE_URL"].present? ? "configured" : "default sqlite",
      image_storage_provider: ENV.fetch("JIUM_IMAGE_STORAGE_PROVIDER", "local"),
      reencode_images_to_webp: ENV.fetch("JIUM_REENCODE_IMAGES_TO_WEBP", "false"),
      admin_emails: AdminAccountPolicy.admin_emails.to_a
    }
  end
end
