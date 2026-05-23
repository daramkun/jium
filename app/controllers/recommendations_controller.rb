class RecommendationsController < ApplicationController
  before_action :require_authentication
  before_action :set_recommendable
  before_action :require_recommendable_access

  def create
    current_user.recommendations.find_or_create_by!(recommendable: @recommendable)
    redirect_back fallback_location: fallback_location, notice: "추천했습니다."
  rescue ActiveRecord::RecordInvalid => e
    redirect_back fallback_location: fallback_location, alert: e.record.errors.full_messages.to_sentence
  end

  def destroy
    current_user.recommendations.where(recommendable: @recommendable).destroy_all
    redirect_back fallback_location: fallback_location, notice: "추천을 취소했습니다."
  end

  private

  def set_recommendable
    @recommendable =
      if params[:author_id].present?
        User.find_by!(slug: params[:author_id])
      elsif params[:page_id].present?
        @work = Work.active.find(params[:work_id])
        @work.pages.find(params[:page_id])
      else
        Work.active.find(params[:work_id])
      end
  end

  def require_recommendable_access
    return unless @recommendable.is_a?(Work) || @recommendable.is_a?(Page)

    work = @recommendable.is_a?(Page) ? @recommendable.work : @recommendable
    return if WorkAccessPolicy.new(current_user, work).read?

    redirect_to root_path, alert: "추천할 권한이 없습니다."
  end

  def fallback_location
    case @recommendable
    when User
      author_works_path(@recommendable)
    when Work
      reader_path(@recommendable)
    when Page
      work_page_path(@recommendable.work, @recommendable)
    end
  end
end
