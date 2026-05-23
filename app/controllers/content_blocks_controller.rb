class ContentBlocksController < ApplicationController
  before_action :require_authentication
  before_action :set_work
  before_action :require_work_management

  def create
    page = @work.pages.find(params[:page_id])
    block = page.content_blocks.create!(content_block_params)
    attach_body_image_if_present!(block)
    WorkRevisionRecorder.record!(work: @work, user: current_user, summary: "블록 추가", changed_fields: %i[content])
    redirect_to edit_work_page_path(@work, page), notice: "블록을 추가했습니다."
  rescue ActiveRecord::RecordInvalid, ArgumentError => e
    redirect_to edit_work_page_path(@work, params[:page_id]), alert: e.message
  end

  def update
    block = editable_block_scope.find(params[:id])
    block.update!(content_block_params)
    attach_body_image_if_present!(block)
    WorkRevisionRecorder.record!(work: @work, user: current_user, summary: "블록 저장", changed_fields: %i[content])
    redirect_to edit_work_page_path(@work, block.page), notice: "블록을 저장했습니다."
  rescue ActiveRecord::RecordInvalid, ArgumentError => e
    redirect_back fallback_location: edit_work_path(@work), alert: e.message
  end

  def destroy
    block = editable_block_scope.find(params[:id])
    page = block.page
    block.image_attachment&.mark_pending_delete!
    block.destroy!
    WorkRevisionRecorder.record!(work: @work, user: current_user, summary: "블록 삭제", changed_fields: %i[content])
    redirect_to edit_work_page_path(@work, page), notice: "블록을 삭제했습니다."
  end

  private

  def set_work
    @work = Work.active.find(params[:work_id])
  end

  def require_work_management
    return if WorkAccessPolicy.new(current_user, @work).manage?

    redirect_to works_path, alert: "작품을 수정할 권한이 없습니다."
  end

  def content_block_params
    params.require(:content_block).permit(:block_type, :position, :body, metadata: {})
  end

  def editable_block_scope
    ContentBlock.joins(:page).where(pages: { work_id: @work.id, deleted_at: nil })
  end

  def attach_body_image_if_present!(block)
    return if params[:image].blank?

    ImageAttachmentCreator.create_body!(user: current_user, work: @work, content_block: block, upload: params[:image])
  end
end
