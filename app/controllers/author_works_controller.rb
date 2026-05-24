class AuthorWorksController < ApplicationController
  PAGE_SIZE = 10

  def show
    @author = User.find_by!(slug: params[:slug])
    @own_work_list = authenticated? && current_user == @author
    if @author.currently_suspended? && !@own_work_list
      redirect_to root_path, alert: "정지된 사용자입니다."
      return
    end

    works = author_works

    @page = page_number
    @works = works.offset((@page - 1) * PAGE_SIZE).limit(PAGE_SIZE)
    @has_next_page = works.offset(@page * PAGE_SIZE).exists?
    @favorite_work_ids = authenticated? ? current_user.work_favorites.where(work_id: @works.map(&:id)).pluck(:work_id) : []

    render "works/index"
  end

  private

  def author_works
    works = @own_work_list ? @author.works : @author.works.publicly_visible
    works.includes(:user, :tags, :cover_image_attachment).latest
  end

  def page_number
    params[:page].to_i.clamp(1, 10_000)
  end
end
