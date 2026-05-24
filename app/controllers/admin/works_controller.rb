class Admin::WorksController < ApplicationController
  before_action :require_authentication
  before_action :require_admin

  def index
    @works = Work.active.includes(:user).latest
  end

  def update
    Work.active.find(params[:id]).update!(work_params)
    redirect_to admin_works_path, notice: "작품 설정을 변경했습니다."
  end

  private

  def work_params
    params.require(:work).permit(:status, :visibility, :suspension_status, :suspended_until, :suspension_reason)
  end
end
