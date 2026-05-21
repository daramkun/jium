class ImageAttachment < ApplicationRecord
  belongs_to :user
  belongs_to :work, optional: true
  belongs_to :content_block, optional: true

  enum :purpose, { body: 0, cover: 1 }, default: :body
  enum :storage_provider, { local: 0, s3: 1 }, default: :local
  enum :encoding_status, { original: 0, encoded: 1, failed: 2 }, default: :original
  enum :status, { active: 0, pending_delete: 1, deleted: 2 }, default: :active

  validates :storage_key, presence: true, uniqueness: true
  validates :filename, :content_type, :original_content_type, presence: true
  validates :byte_size, :original_byte_size, numericality: { only_integer: true, greater_than: 0 }
  validate :cover_images_attach_to_work

  scope :pending_purge, ->(before_time) { pending_delete.where("deleted_at <= ?", before_time) }

  def mark_pending_delete!
    update!(status: :pending_delete, deleted_at: Time.current)
  end

  private

  def cover_images_attach_to_work
    return unless cover?
    return if work_id.present? && content_block_id.blank?

    errors.add(:base, "cover images must attach to a work only")
  end
end
