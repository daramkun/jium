class ChaptersController < ApplicationController
  before_action :require_authentication
  before_action :set_work
  before_action :require_work_management

  def create
    redirect_to edit_work_path(@work), alert: "단문은 챕터를 직접 관리하지 않습니다." and return if @work.short_form?

    @work.chapters.create!(chapter_params)
    redirect_to edit_work_path(@work), notice: "챕터를 추가했습니다."
  end

  def update
    redirect_to edit_work_path(@work), alert: "단문은 챕터를 직접 관리하지 않습니다." and return if @work.short_form?

    @work.chapters.find(params[:id]).update!(chapter_params)
    redirect_to edit_work_path(@work), notice: "챕터를 저장했습니다."
  end

  def destroy
    redirect_to edit_work_path(@work), alert: "단문은 챕터를 직접 관리하지 않습니다." and return if @work.short_form?

    @work.chapters.find(params[:id]).destroy!
    redirect_to edit_work_path(@work), notice: "챕터를 삭제했습니다."
  end

  private

  def set_work
    @work = Work.find(params[:work_id])
  end

  def require_work_management
    return if WorkAccessPolicy.new(current_user, @work).manage?

    redirect_to works_path, alert: "작품을 수정할 권한이 없습니다."
  end

  def chapter_params
    params.require(:chapter).permit(:title, :position)
  end
end
