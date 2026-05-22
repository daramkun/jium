class WorkFavorite < ApplicationRecord
  belongs_to :user
  belongs_to :work

  validates :work_id, uniqueness: { scope: :user_id }
  validate :cannot_favorite_own_work

  private

  def cannot_favorite_own_work
    errors.add(:work, "cannot belong to you") if user_id.present? && work&.user_id == user_id
  end
end
