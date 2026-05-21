class ReaderController < ApplicationController
  def show
    @work = Work.find(params[:work_id])
    unless WorkAccessPolicy.new(current_user, @work).read?
      redirect_to root_path, alert: "작품을 읽을 권한이 없습니다."
      return
    end

    @pages = @work.pages.includes(:content_blocks).order(:chapter_id, :position)
  end
end
