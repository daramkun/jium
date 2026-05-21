class PurgeDeletedImagesJob < ApplicationJob
  queue_as :default

  def perform
    grace_period = ENV.fetch("JIUM_IMAGE_PURGE_GRACE_PERIOD_SECONDS", 86_400).to_i.seconds
    storage = ImageStorage.build

    ImageAttachment.pending_purge(Time.current - grace_period).find_each do |attachment|
      next if still_referenced?(attachment)

      storage.delete(attachment.storage_key)
      attachment.update!(status: :deleted, purged_at: Time.current)
    rescue StandardError
      next
    end
  end

  private

  def still_referenced?(attachment)
    Work.exists?(cover_image_attachment_id: attachment.id) || ContentBlock.exists?(id: attachment.content_block_id)
  end
end
