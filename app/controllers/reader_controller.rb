class ReaderController < ApplicationController
  def show
    @work = Work.active.find(params[:work_id])
    unless WorkAccessPolicy.new(current_user, @work).read?
      redirect_to root_path, alert: "작품을 읽을 권한이 없습니다."
      return
    end

    @chapters = @work.chapters.includes(pages: { content_blocks: :image_attachment }).order(:position)
    @favorite_work_ids = authenticated? ? current_user.work_favorites.where(work: @work).pluck(:work_id) : []
    @reader_content_token = reader_content_token(@work)
  end
end
