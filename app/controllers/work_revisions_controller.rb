class WorkRevisionsController < ApplicationController
  before_action :require_authentication
  before_action :set_work

  def index
    unless WorkAccessPolicy.new(current_user, @work).manage?
      redirect_to works_path, alert: "수정 기록을 볼 권한이 없습니다."
      return
    end

    @revisions = @work.work_revisions.includes(:user).order(revision_number: :desc)
  end

  private

  def set_work
    @work = Work.active.find(params[:work_id])
  end
end
