class Admin::UsersController < ApplicationController
  before_action :require_authentication
  before_action :require_admin

  def index
    @users = User.order(:email)
  end

  def update
    user = User.find_by!(slug: params[:id])
    if user == current_user
      redirect_to admin_users_path, alert: "본인 계정의 권한이나 정지 상태는 변경할 수 없습니다."
      return
    end

    user.update!(user_params)
    redirect_to admin_users_path, notice: "사용자 권한을 변경했습니다."
  end

  private

  def user_params
    params.require(:user).permit(:role, :suspension_status, :suspended_until, :suspension_reason)
  end
end
