class Admin::UsersController < ApplicationController
  before_action :require_authentication
  before_action :require_admin

  def index
    @users = User.order(:email)
  end

  def update
    user = User.find_by!(slug: params[:id])
    user.update!(user_params)
    redirect_to admin_users_path, notice: "사용자 권한을 변경했습니다."
  end

  private

  def user_params
    params.require(:user).permit(:role, :suspension_status, :suspended_until, :suspension_reason)
  end
end
