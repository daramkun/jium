class AuthorFavorite < ApplicationRecord
  belongs_to :user
  belongs_to :author, class_name: "User"

  validates :author_id, uniqueness: { scope: :user_id }
  validate :cannot_favorite_self

  private

  def cannot_favorite_self
    errors.add(:author, "cannot be yourself") if user_id.present? && user_id == author_id
  end
end
