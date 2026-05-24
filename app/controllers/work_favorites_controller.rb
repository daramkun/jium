class WorkFavoritesController < ApplicationController
  before_action :require_authentication
  before_action :set_work, only: [ :create, :destroy ]

  def index
    @works = current_user.favorite_works.publicly_visible.includes(:user, :tags, :cover_image_attachment).latest
    @favorite_work_ids = @works.pluck(:id)
    @authors = current_user.favorite_authors
      .merge(User.not_currently_suspended)
      .joins(:works)
      .merge(Work.publicly_visible)
      .select("users.*, COUNT(works.id) AS public_works_count")
      .group("users.id")
      .order("users.display_name ASC")
    @favorite_author_ids = @authors.map(&:id)
  end

  def create
    current_user.work_favorites.find_or_create_by!(work: @work)
    redirect_back fallback_location: reader_path(@work), notice: "작품을 찜했습니다."
  rescue ActiveRecord::RecordInvalid => e
    redirect_back fallback_location: reader_path(@work), alert: e.record.errors.full_messages.to_sentence
  end

  def destroy
    current_user.work_favorites.where(work: @work).destroy_all
    redirect_back fallback_location: reader_path(@work), notice: "작품 찜을 해제했습니다."
  end

  private

  def set_work
    @work = Work.active.find(params[:work_id])
  end
end
