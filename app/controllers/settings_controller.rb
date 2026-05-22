class SettingsController < ApplicationController
  before_action :require_authentication

  def show
  end

  def update
    current_user.update!(settings_params)
    session[:locale] = current_user.preferred_locale.presence&.to_sym
    redirect_to settings_path, notice: "설정을 저장했습니다."
  rescue ActiveRecord::RecordInvalid => e
    redirect_to settings_path, alert: e.record.errors.full_messages.to_sentence
  end

  def destroy
    current_user.destroy!
    reset_session
    redirect_to root_path, notice: "탈퇴가 완료되었습니다."
  end

  private

  def settings_params
    params.require(:user).permit(:preferred_locale, :preferred_theme)
  end
end
