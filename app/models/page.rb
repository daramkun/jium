class Page < ApplicationRecord
  include SoftDeletable

  belongs_to :work
  belongs_to :chapter
  has_many :content_blocks, dependent: :destroy
  has_many :reader_access_logs, dependent: :nullify
  has_many :page_views, dependent: :destroy
  has_many :recommendations, as: :recommendable, dependent: :destroy

  before_validation :assign_work_from_chapter

  validates :position, numericality: { only_integer: true, greater_than: 0 }
  validates :position, uniqueness: { scope: [ :work_id, :chapter_id ], conditions: -> { active } }
  validates :views_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :chapter_belongs_to_work

  def display_title
    "#{chapter.title} - #{position}"
  end

  private

  def assign_work_from_chapter
    self.work ||= chapter&.work
  end

  def chapter_belongs_to_work
    return if chapter.blank? || chapter.work_id == work_id

    errors.add(:chapter, "must belong to the same work")
  end
end
