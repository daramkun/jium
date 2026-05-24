class WorkAccessPolicy
  def initialize(user, work)
    @user = user
    @work = work
  end

  def manage?
    return false if user.blank?

    user.admin? || work.user_id == user.id
  end

  def read?
    return false if work.deleted?
    return false if work.currently_suspended? || work.user.currently_suspended?
    return true if work.public_visibility? && !work.archived?
    return false if user.blank?
    return true if manage?

    work.private_visibility? && work.share_invitations.accepted.exists?(invitee_id: user.id)
  end

  private

  attr_reader :user, :work
end
