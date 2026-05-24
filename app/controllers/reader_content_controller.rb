class ReaderContentController < ApplicationController
  RATE_LIMIT_WINDOW = 1.minute
  RATE_LIMIT_MAX_REQUESTS = 120

  before_action :set_work
  before_action :require_read_access
  before_action :verify_reader_content_token
  before_action :enforce_rate_limit

  def work
    response.headers["Cache-Control"] = "no-store"
    @chapters = @work.chapters.includes(pages: { content_blocks: :image_attachment }).order(:position)
    increment_page_views(@chapters.flat_map(&:pages))
    record_reader_access
    render partial: "reader/content", formats: :html, locals: { work: @work, chapters: @chapters }
  end

  def page
    response.headers["Cache-Control"] = "no-store"
    @page = @work.pages.includes(content_blocks: :image_attachment).find(params[:page_id])
    increment_page_views([ @page ])
    response.headers["X-Page-Views-Count"] = @page.views_count.to_s
    record_reader_access(page: @page)
    render partial: "reader/page_content", formats: :html, locals: { page: @page }
  end

  private

  def set_work
    @work = Work.active.find(params[:work_id])
  end

  def require_read_access
    return if WorkAccessPolicy.new(current_user, @work).read?

    head :forbidden
  end

  def verify_reader_content_token
    payload = Rails.application.message_verifier(:reader_content).verified(params[:reader_token].to_s)
    expected_user_id = authenticated? ? current_user.id : nil

    return if payload.present? &&
      payload["work_id"] == @work.id &&
      payload["user_id"] == expected_user_id &&
      payload["reader_session_key"] == reader_session_key

    head :forbidden
  end

  def enforce_rate_limit
    key = "reader-content-rate:#{current_user&.id || "guest"}:#{reader_session_key}:#{@work.id}"
    count = Rails.cache.read(key).to_i + 1
    Rails.cache.write(key, count, expires_in: RATE_LIMIT_WINDOW)

    head :too_many_requests if count > RATE_LIMIT_MAX_REQUESTS
  end

  def record_reader_access(page: nil)
    ReaderAccessLog.create!(
      user: current_user,
      work: @work,
      page:,
      ip_address: request.remote_ip,
      user_agent: request.user_agent.to_s.truncate(255),
      accessed_at: Time.current
    )
  end

  def increment_page_views(pages)
    pages.each do |page|
      PageView.create!(page:, ip_address: request.remote_ip, viewed_at: Time.current)
      page.increment!(:views_count, touch: false)
    rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
      page.reload
    end
  end
end
