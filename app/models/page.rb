class Page < ApplicationRecord
  belongs_to :work
  belongs_to :chapter
  has_many :content_blocks, dependent: :destroy

  validates :position, numericality: { only_integer: true, greater_than: 0 }
  validates :position, uniqueness: { scope: [ :work_id, :chapter_id ] }
  validate :chapter_belongs_to_work

  def display_title
    "#{chapter.title} #{position}"
  end

  private

  def chapter_belongs_to_work
    return if chapter.blank? || chapter.work_id == work_id

    errors.add(:chapter, "must belong to the same work")
  end
end
