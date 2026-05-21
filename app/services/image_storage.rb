class ImageStorage
  def self.build(provider: ENV.fetch("JIUM_IMAGE_STORAGE_PROVIDER", "local"))
    case provider
    when "local"
      ImageStorage::Local.new
    when "s3"
      ImageStorage::S3.new
    else
      raise ArgumentError, "unsupported image storage provider: #{provider}"
    end
  end
end
