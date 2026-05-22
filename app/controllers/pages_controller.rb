class PagesController < ApplicationController
  before_action :require_authentication
  before_action :set_work
  before_action :require_work_management

  def show
    @page = @work.pages.includes(content_blocks: :image_attachment).find(params[:id])
  end

  def new
    redirect_to edit_work_path(@work), alert: "단문은 페이지를 직접 관리하지 않습니다." and return if @work.short_form?

    @chapter = @work.chapters.find(params[:chapter_id])
    @page = @work.pages.new(chapter: @chapter, position: @chapter.pages.count + 1)
  end

  def edit
    @page = editable_page_scope.includes(content_blocks: :image_attachment).find(params[:id])
    @document_html = PageDocument.to_html(@page)
  end

  def create
    redirect_to edit_work_path(@work), alert: "단문은 페이지를 직접 관리하지 않습니다." and return if @work.short_form?

    page = @work.pages.create!(page_create_params)
    redirect_to edit_work_page_path(@work, page), notice: "페이지를 추가했습니다."
  rescue ActiveRecord::RecordInvalid => e
    @page = e.record
    @chapter = @page.chapter
    render :new, status: :unprocessable_entity
  end

  def update
    page = editable_page_scope.find(params[:id])
    ActiveRecord::Base.transaction do
      page.update!(page_params) if @work.novel?
      PageDocument.apply!(page:, html: params[:document_html], user: current_user, image_upload: params[:image]) if params.key?(:document_html)
      WorkRevisionRecorder.record!(work: @work, user: current_user, summary: "페이지 저장", changed_fields: %i[page content])
    end
    redirect_to edit_work_page_path(@work, page), notice: "페이지를 저장했습니다."
  rescue ActiveRecord::RecordInvalid, ArgumentError => e
    @page = page || editable_page_scope.find(params[:id])
    @document_html = params[:document_html]
    @page.errors.add(:base, e.message) if e.is_a?(ArgumentError)
    render :edit, status: :unprocessable_entity
  end

  def destroy
    redirect_to edit_work_path(@work), alert: "단문은 페이지를 직접 관리하지 않습니다." and return if @work.short_form?

    @work.pages.find(params[:id]).destroy!
    redirect_to edit_work_path(@work), notice: "페이지를 삭제했습니다."
  end

  private

  def set_work
    @work = Work.find(params[:work_id])
  end

  def require_work_management
    return if WorkAccessPolicy.new(current_user, @work).manage?

    redirect_to works_path, alert: "작품을 수정할 권한이 없습니다."
  end

  def editable_page_scope
    return @work.pages if @work.novel?

    @work.pages.where(id: @work.primary_page&.id)
  end

  def page_params
    params.require(:page).permit(:title, :position, :chapter_id)
  end

  def page_create_params
    permitted = params.require(:page).permit(:position, :chapter_id)
    chapter = @work.chapters.find(permitted[:chapter_id])
    position = permitted[:position].presence || chapter.pages.count + 1
    permitted.merge(title: "#{chapter.title} #{position}")
  end
end
