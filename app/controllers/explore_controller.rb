class ExploreController < ApplicationController
  def index
    @works = Work.publicly_visible.includes(:user, :tags).latest
    @works = @works.where("works.title LIKE ?", "%#{params[:q]}%") if params[:q].present?
    @works = @works.where(user_id: params[:author_id]) if params[:author_id].present?
    @works = @works.where(work_type: params[:work_type]) if params[:work_type].present?
    @works = @works.joins(:tags).where(tags: { normalized_name: Tag.normalize_name(params[:tag]) }) if params[:tag].present?
    @favorite_work_ids = authenticated? ? current_user.work_favorites.where(work_id: @works.map(&:id)).pluck(:work_id) : []
  end
end
