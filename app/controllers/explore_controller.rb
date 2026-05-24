class ExploreController < ApplicationController
  def index
    @query = params[:q].to_s.strip
    @works = Work.publicly_visible.includes(:user, :tags, :cover_image_attachment).latest
    if @query.present?
      query = "%#{@query}%"
      @works = @works.joins(:user).left_joins(:tags)
        .where(
          "works.title LIKE :query OR users.display_name LIKE :query OR users.email LIKE :query OR tags.name LIKE :query OR tags.normalized_name LIKE :query",
          query:
        )
    end
    @works = @works.where(user_id: params[:author_id]) if params[:author_id].present?
    @works = @works.where(work_type: params[:work_type]) if params[:work_type].present?
    @works = @works.joins(:tags).where(tags: { normalized_name: Tag.normalize_name(params[:tag]) }) if params[:tag].present?
    @works = @works.distinct
    @favorite_work_ids = authenticated? ? current_user.work_favorites.where(work_id: @works.map(&:id)).pluck(:work_id) : []

    @authors = User.not_currently_suspended.left_joins(:works)
      .select("users.*, #{public_work_count_sql} AS public_works_count")
      .group("users.id")
      .order("users.display_name ASC")
    if @query.present?
      query = "%#{@query}%"
      @authors = @authors.where("users.display_name LIKE :query OR users.email LIKE :query", query:)
    else
      @authors = @authors.having("#{public_work_count_sql} > 0")
    end
    @favorite_author_ids = authenticated? ? current_user.author_favorites.where(author_id: @authors.map(&:id)).pluck(:author_id) : []
  end

  private

  def public_work_count_sql
    public_visibility = Work.visibilities.fetch("public_visibility")
    archived = Work.statuses.fetch("archived")
    unsuspended = Work.suspension_statuses.fetch("unsuspended")
    temporarily_suspended = Work.suspension_statuses.fetch("temporarily_suspended")

    ActiveRecord::Base.sanitize_sql_array(
      [
        "COUNT(CASE WHEN works.deleted_at IS NULL AND works.visibility = ? AND works.status != ? AND (works.suspension_status = ? OR (works.suspension_status = ? AND works.suspended_until <= ?)) THEN 1 END)",
        public_visibility,
        archived,
        unsuspended,
        temporarily_suspended,
        Time.current
      ]
    )
  end
end
