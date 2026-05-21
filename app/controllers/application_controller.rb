class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user, :authenticated?

  private

  def current_user
    Current.user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def authenticated?
    current_user.present?
  end

  def require_authentication
    return if authenticated?

    redirect_to new_session_path, alert: "로그인이 필요합니다."
  end

  def require_admin
    return if current_user&.admin?

    redirect_to root_path, alert: "관리자 권한이 필요합니다."
  end

  def start_new_session_for(user)
    reset_session
    session[:user_id] = user.id
    Current.user = user
  end
end
