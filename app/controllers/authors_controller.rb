class AuthorsController < ApplicationController
  before_action :require_authentication, only: :favorites

  def index
    @authors = User.joins(:works)
      .merge(Work.publicly_visible)
      .select("users.*, COUNT(works.id) AS public_works_count")
      .group("users.id")
      .order("users.display_name ASC")
    @authors = @authors.where("users.display_name LIKE ? OR users.email LIKE ?", "%#{params[:q]}%", "%#{params[:q]}%") if params[:q].present?
    @favorite_author_ids = favorite_author_ids(@authors)
  end

  def favorites
    @authors = current_user.favorite_authors
      .joins(:works)
      .merge(Work.publicly_visible)
      .select("users.*, COUNT(works.id) AS public_works_count")
      .group("users.id")
      .order("users.display_name ASC")
    @favorite_author_ids = @authors.map(&:id)
    render :index
  end

  private

  def favorite_author_ids(authors)
    return [] unless authenticated?

    current_user.author_favorites.where(author_id: authors.map(&:id)).pluck(:author_id)
  end
end
