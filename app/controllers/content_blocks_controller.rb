class ContentBlocksController < ApplicationController
  before_action :require_authentication
  before_action :set_work
  before_action :require_work_management

  def create
    page = @work.pages.find(params[:page_id])
    page.content_blocks.create!(content_block_params)
    redirect_to edit_work_path(@work), notice: "블록을 추가했습니다."
  end

  def update
    block = ContentBlock.joins(:page).where(pages: { work_id: @work.id }).find(params[:id])
    block.update!(content_block_params)
    redirect_to edit_work_path(@work), notice: "블록을 저장했습니다."
  end

  def destroy
    ContentBlock.joins(:page).where(pages: { work_id: @work.id }).find(params[:id]).destroy!
    redirect_to edit_work_path(@work), notice: "블록을 삭제했습니다."
  end

  private

  def set_work
    @work = Work.find(params[:work_id])
  end

  def require_work_management
    return if WorkAccessPolicy.new(current_user, @work).manage?

    redirect_to works_path, alert: "작품을 수정할 권한이 없습니다."
  end

  def content_block_params
    params.require(:content_block).permit(:block_type, :position, :body, metadata: {})
  end
end
