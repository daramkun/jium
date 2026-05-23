class Admin::UsersController < ApplicationController
  before_action :require_authentication
  before_action :require_admin

  def index
    @users = User.order(:email)
  end

  def update
    user = User.find_by!(slug: params[:id])
    user.update!(role: params.require(:user).permit(:role)[:role])
    redirect_to admin_users_path, notice: "사용자 권한을 변경했습니다."
  end
end
