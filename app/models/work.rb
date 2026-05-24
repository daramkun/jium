class Work < ApplicationRecord
  include SoftDeletable

  belongs_to :user
  belongs_to :cover_image_attachment, class_name: "ImageAttachment", optional: true

  has_many :chapters, -> { active }
  has_many :all_chapters, class_name: "Chapter", dependent: :destroy, inverse_of: :work
  has_many :pages, -> { active }
  has_many :all_pages, class_name: "Page", dependent: :destroy, inverse_of: :work
  has_many :work_tags, dependent: :destroy
  has_many :tags, through: :work_tags
  has_many :work_revisions, dependent: :destroy
  has_many :reader_access_logs, dependent: :destroy
  has_many :image_attachments, dependent: :nullify
  has_many :share_invitations, dependent: :destroy
  has_many :work_favorites, dependent: :destroy
  has_many :favorited_by_users, through: :work_favorites, source: :user
  has_many :recommendations, as: :recommendable, dependent: :destroy

  enum :work_type, { short_form: 0, novel: 1 }, default: :short_form
  enum :visibility, { private_visibility: 0, public_visibility: 1, invited_visibility: 2 }, default: :private_visibility
  enum :status, { draft: 0, serializing: 1, published: 2, archived: 3 }, default: :draft

  validates :title, presence: true, length: { maximum: 200 }
  validates :description, length: { maximum: 2_000 }
  validates :current_revision_number, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :cover_image_belongs_to_work

  scope :publicly_visible, -> { active.public_visibility.where.not(status: :archived) }
  scope :latest, -> { order(Arel.sql("COALESCE(works.published_at, works.updated_at) DESC")) }

  def soft_delete!(deleted_time = Time.current)
    transaction do
      all_pages.active.update_all(deleted_at: deleted_time, updated_at: deleted_time)
      all_chapters.active.update_all(deleted_at: deleted_time, updated_at: deleted_time)
      update!(deleted_at: deleted_time)
    end
  end

  def default_chapter
    chapters.order(:position).first
  end

  def primary_page
    pages.joins(:chapter).order("chapters.position ASC", "pages.position ASC").first
  end

  private

  def cover_image_belongs_to_work
    return if cover_image_attachment.blank?
    return if cover_image_attachment.cover? && (cover_image_attachment.work_id.blank? || cover_image_attachment.work_id == id)

    errors.add(:cover_image_attachment, "must be a cover image for this work")
  end
end
