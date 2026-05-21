class ShareInvitation < ApplicationRecord
  belongs_to :work
  belongs_to :inviter, class_name: "User"
  belongs_to :invitee, class_name: "User"

  enum :status, { pending: 0, accepted: 1, revoked: 2 }, default: :pending

  validates :invitee_id, uniqueness: { scope: :work_id }
  validate :inviter_owns_work
  validate :invitee_is_not_owner

  private

  def inviter_owns_work
    return if work.blank? || inviter.blank? || work.user_id == inviter_id

    errors.add(:inviter, "must own the work")
  end

  def invitee_is_not_owner
    return if work.blank? || invitee.blank? || work.user_id != invitee_id

    errors.add(:invitee, "cannot be the work owner")
  end
end
