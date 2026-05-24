require "securerandom"
require "stringio"

class ImageAttachmentCreator
  def self.create_cover!(user:, work:, upload:)
    validation = ImageUploadValidator.call(upload)
    raise ArgumentError, validation.error unless validation.valid?

    key = storage_key_for("covers", upload)
    provider = ENV.fetch("JIUM_IMAGE_STORAGE_PROVIDER", "local")
    ImageStorage.build(provider:).store(upload, key:)

    attachment = work.image_attachments.create!(
      user:,
      purpose: :cover,
      storage_provider: provider,
      storage_key: key,
      filename: upload.original_filename,
      content_type: upload.content_type,
      byte_size: upload.size,
      original_content_type: upload.content_type,
      original_byte_size: upload.size,
      encoded_content_type: ENV["JIUM_REENCODE_IMAGES_TO_WEBP"] == "true" ? "image/webp" : upload.content_type,
      encoding_status: ENV["JIUM_REENCODE_IMAGES_TO_WEBP"] == "true" ? :encoded : :original
    )

    work.cover_image_attachment&.mark_pending_delete!
    work.update!(cover_image_attachment: attachment)
    attachment
  end

  def self.create_generated_cover!(user:, work:, content:, filename: "generated-cover.svg", content_type: "image/svg+xml")
    key = storage_key_for_filename("covers", filename)
    provider = ENV.fetch("JIUM_IMAGE_STORAGE_PROVIDER", "local")
    upload = StringIO.new(content)
    ImageStorage.build(provider:).store(upload, key:)

    attachment = work.image_attachments.create!(
      user:,
      purpose: :cover,
      storage_provider: provider,
      storage_key: key,
      filename:,
      content_type:,
      byte_size: content.bytesize,
      original_content_type: content_type,
      original_byte_size: content.bytesize,
      encoded_content_type: content_type,
      encoding_status: :original
    )

    work.cover_image_attachment&.mark_pending_delete!
    work.update!(cover_image_attachment: attachment)
    attachment
  end

  def self.create_body!(user:, work:, content_block:, upload:)
    validation = ImageUploadValidator.call(upload)
    raise ArgumentError, validation.error unless validation.valid?

    key = storage_key_for("body", upload)
    provider = ENV.fetch("JIUM_IMAGE_STORAGE_PROVIDER", "local")
    ImageStorage.build(provider:).store(upload, key:)

    if (previous_attachment = content_block.image_attachment)
      previous_attachment.mark_pending_delete!
      previous_attachment.update!(content_block: nil)
    end
    work.image_attachments.create!(
      user:,
      content_block:,
      purpose: :body,
      storage_provider: provider,
      storage_key: key,
      filename: upload.original_filename,
      content_type: upload.content_type,
      byte_size: upload.size,
      original_content_type: upload.content_type,
      original_byte_size: upload.size,
      encoded_content_type: ENV["JIUM_REENCODE_IMAGES_TO_WEBP"] == "true" ? "image/webp" : upload.content_type,
      encoding_status: ENV["JIUM_REENCODE_IMAGES_TO_WEBP"] == "true" ? :encoded : :original
    )
  end

  def self.create_body_upload!(user:, work:, upload:)
    validation = ImageUploadValidator.call(upload)
    raise ArgumentError, validation.error unless validation.valid?

    key = storage_key_for("body", upload)
    provider = ENV.fetch("JIUM_IMAGE_STORAGE_PROVIDER", "local")
    ImageStorage.build(provider:).store(upload, key:)

    work.image_attachments.create!(
      user:,
      purpose: :body,
      storage_provider: provider,
      storage_key: key,
      filename: upload.original_filename,
      content_type: upload.content_type,
      byte_size: upload.size,
      original_content_type: upload.content_type,
      original_byte_size: upload.size,
      encoded_content_type: ENV["JIUM_REENCODE_IMAGES_TO_WEBP"] == "true" ? "image/webp" : upload.content_type,
      encoding_status: ENV["JIUM_REENCODE_IMAGES_TO_WEBP"] == "true" ? :encoded : :original
    )
  end

  def self.storage_key_for(directory, upload)
    storage_key_for_filename(directory, upload.original_filename)
  end

  def self.storage_key_for_filename(directory, filename)
    "#{directory}/#{SecureRandom.uuid}-#{safe_filename(filename)}"
  end

  def self.safe_filename(filename)
    sanitized = File.basename(filename.to_s).gsub(/[^A-Za-z0-9._-]/, "_")
    sanitized = sanitized.gsub(/\A\.+\z/, "")
    sanitized.presence || "upload"
  end
end
