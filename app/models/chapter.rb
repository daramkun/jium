class Chapter < ApplicationRecord
  include SoftDeletable

  belongs_to :work
  has_many :pages, -> { active }
  has_many :all_pages, class_name: "Page", dependent: :destroy, inverse_of: :chapter

  validates :title, presence: true, length: { maximum: 200 }
  validates :position, numericality: { only_integer: true, greater_than: 0 }
  validates :position, uniqueness: { scope: :work_id, conditions: -> { active } }

  def soft_delete!(deleted_time = Time.current)
    transaction do
      all_pages.active.update_all(deleted_at: deleted_time, updated_at: deleted_time)
      update!(deleted_at: deleted_time)
    end
  end
end
