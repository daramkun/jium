class Page < ApplicationRecord
  belongs_to :work
  belongs_to :chapter, optional: true
  has_many :content_blocks, dependent: :destroy

  validates :title, presence: true, length: { maximum: 200 }
  validates :position, numericality: { only_integer: true, greater_than: 0 }
  validates :position, uniqueness: { scope: [ :work_id, :chapter_id ], allow_nil: true }
  validate :unique_short_form_position
  validate :chapter_belongs_to_work

  private

  def chapter_belongs_to_work
    return if chapter.blank? || chapter.work_id == work_id

    errors.add(:chapter, "must belong to the same work")
  end

  def unique_short_form_position
    return if chapter_id.present? || work_id.blank? || position.blank?

    matching_pages = self.class.where(work_id:, chapter_id: nil, position:)
    matching_pages = matching_pages.where.not(id:) if persisted?
    errors.add(:position, "has already been taken") if matching_pages.exists?
  end
end
