class ApplicationController < ActionController::Base
  READER_FONT_OPTIONS = {
    "noto_sans" => "Noto Sans",
    "noto_serif" => "Noto Serif",
    "nanum_gothic" => "Nanum Gothic",
    "nanum_myeongjo" => "Nanum Myeongjo"
  }.freeze
  DEFAULT_READER_FONT = "noto_serif"

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  around_action :switch_locale

  helper_method :current_user, :authenticated?, :available_locales, :reader_font_options, :selected_reader_font, :reader_font_class, :theme_class

  def default_url_options
    I18n.locale == I18n.default_locale ? {} : { locale: I18n.locale }
  end

  private

  def switch_locale(&action)
    I18n.with_locale(selected_locale, &action)
  end

  def selected_locale
    requested_locale = params[:locale].presence&.to_sym
    session[:locale] = requested_locale if available_locales.include?(requested_locale)
    session[:locale].presence || current_user&.preferred_locale&.to_sym || browser_locale || I18n.default_locale
  end

  def available_locales
    I18n.available_locales
  end

  def browser_locale
    request.env.fetch("HTTP_ACCEPT_LANGUAGE", "").split(",").filter_map do |language|
      language.split(";").first&.split("-")&.first&.downcase&.to_sym
    end.find { |locale| available_locales.include?(locale) }
  end

  def reader_font_options
    READER_FONT_OPTIONS
  end

  def selected_reader_font
    DEFAULT_READER_FONT
  end

  def reader_font_class
    "reader-font-#{selected_reader_font.tr("_", "-")}"
  end

  def theme_class
    "theme-#{current_user&.preferred_theme.presence || "system"}"
  end

  def current_user
    Current.user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def authenticated?
    current_user.present?
  end

  def require_authentication
    if current_user&.currently_suspended?
      reset_session
      redirect_to new_session_path, alert: "정지된 계정입니다."
      return
    end

    return if authenticated?

    redirect_to new_session_path, alert: "로그인이 필요합니다."
  end

  def require_admin
    return if current_user&.admin?

    redirect_to root_path, alert: "관리자 권한이 필요합니다."
  end

  def reader_content_token(work)
    Rails.application.message_verifier(:reader_content).generate(
      { "work_id" => work.id, "user_id" => current_user&.id, "reader_session_key" => reader_session_key },
      expires_in: 5.minutes
    )
  end

  def reader_session_key
    session[:reader_session_key] ||= SecureRandom.hex(16)
  end

  def start_new_session_for(user)
    reset_session
    session[:user_id] = user.id
    Current.user = user
  end
end
