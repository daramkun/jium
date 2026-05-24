class WorkCoversController < ApplicationController
  before_action :require_authentication
  before_action :set_work
  before_action :require_work_management

  def destroy
    ActiveRecord::Base.transaction do
      @work.cover_image_attachment&.mark_pending_delete!
      @work.update!(cover_image_attachment: nil)
      WorkRevisionRecorder.record!(work: @work, user: current_user, summary: "표지 삭제", changed_fields: %i[cover])
    end

    redirect_to edit_work_path(@work), notice: "표지를 삭제했습니다."
  end

  private

  def set_work
    @work = Work.active.find(params[:work_id])
  end

  def require_work_management
    return if WorkAccessPolicy.new(current_user, @work).manage?

    redirect_to author_works_path(current_user), alert: "작품을 수정할 권한이 없습니다."
  end
end
