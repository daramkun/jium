class ExploreController < ApplicationController
  def index
    @works = Work.publicly_visible.includes(:user, :tags).latest
    if params[:q].present?
      query = "%#{params[:q]}%"
      @works = @works.joins(:user)
        .where("works.title LIKE :query OR users.display_name LIKE :query OR users.email LIKE :query", query:)
    end
    @works = @works.where(user_id: params[:author_id]) if params[:author_id].present?
    @works = @works.where(work_type: params[:work_type]) if params[:work_type].present?
    @works = @works.joins(:tags).where(tags: { normalized_name: Tag.normalize_name(params[:tag]) }) if params[:tag].present?
    @works = @works.distinct
    @favorite_work_ids = authenticated? ? current_user.work_favorites.where(work_id: @works.map(&:id)).pluck(:work_id) : []

    @authors = User.joins(:works)
      .merge(Work.publicly_visible)
      .select("users.*, COUNT(works.id) AS public_works_count")
      .group("users.id")
      .order("users.display_name ASC")
    if params[:q].present?
      query = "%#{params[:q]}%"
      @authors = @authors.where("users.display_name LIKE :query OR users.email LIKE :query", query:)
    end
    @favorite_author_ids = authenticated? ? current_user.author_favorites.where(author_id: @authors.map(&:id)).pluck(:author_id) : []
  end
end
