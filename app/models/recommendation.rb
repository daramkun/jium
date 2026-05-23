class Recommendation < ApplicationRecord
  belongs_to :user
  belongs_to :recommendable, polymorphic: true, counter_cache: true

  RECOMMENDABLE_TYPES = %w[User Work Page].freeze

  validates :recommendable_type, inclusion: { in: RECOMMENDABLE_TYPES }
  validates :recommendable_id, uniqueness: { scope: [ :user_id, :recommendable_type ] }
  validate :cannot_recommend_own_target

  private

  def cannot_recommend_own_target
    return if user_id.blank? || recommendable.blank?

    owner_id =
      case recommendable
      when User
        recommendable.id
      when Work
        recommendable.user_id
      when Page
        recommendable.work&.user_id
      end

    errors.add(:recommendable, "cannot belong to you") if owner_id == user_id
  end
end
