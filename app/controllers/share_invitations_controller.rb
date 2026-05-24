class ShareInvitationsController < ApplicationController
  before_action :require_authentication
  before_action :set_work
  before_action :require_work_management

  def create
    redirect_to edit_work_path(@work), alert: "비공개 작품만 초대할 수 있습니다." and return unless @work.private_visibility?

    invitee = User.find_by!("lower(email) = ?", params[:email].to_s.strip.downcase)
    @work.share_invitations.create!(inviter: current_user, invitee:, status: :accepted)
    redirect_to edit_work_path(@work), notice: "초대했습니다."
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotFound => e
    redirect_to edit_work_path(@work), alert: e.message
  end

  def destroy
    @work.share_invitations.find(params[:id]).destroy!
    redirect_to edit_work_path(@work), notice: "초대를 삭제했습니다."
  end

  private

  def set_work
    @work = Work.active.find(params[:work_id])
  end

  def require_work_management
    return if WorkAccessPolicy.new(current_user, @work).manage?

    redirect_to works_path, alert: "초대를 관리할 권한이 없습니다."
  end
end
