class SessionsController < ApplicationController
  def new
    redirect_to root_path if authenticated?
  end

  def create
    user = User.authenticate_by_email(params[:email], params[:password])

    if user&.currently_suspended?
      flash.now[:alert] = "정지된 계정입니다."
      render :new, status: :unprocessable_entity
    elsif user
      start_new_session_for(user)
      redirect_to root_path, notice: "로그인했습니다."
    else
      flash.now[:alert] = "이메일 또는 비밀번호가 올바르지 않습니다."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "로그아웃했습니다."
  end
end
