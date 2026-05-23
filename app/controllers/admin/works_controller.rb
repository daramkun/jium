class Admin::WorksController < ApplicationController
  before_action :require_authentication
  before_action :require_admin

  def index
    @works = Work.active.includes(:user).latest
  end

  def update
    Work.active.find(params[:id]).update!(params.require(:work).permit(:status, :visibility))
    redirect_to admin_works_path, notice: "작품 설정을 변경했습니다."
  end
end
