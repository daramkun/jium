class ChaptersController < ApplicationController
  before_action :require_authentication
  before_action :set_work
  before_action :require_work_management
  before_action :reject_short_form_chapter_management

  def new
    @chapter = @work.chapters.new
  end

  def edit
    @chapter = @work.chapters.includes(pages: :content_blocks).find(params[:id])
  end

  def create
    chapter = @work.chapters.create!(chapter_create_params)
    redirect_to edit_work_chapter_path(@work, chapter), notice: "챕터를 추가했습니다."
  rescue ActiveRecord::RecordInvalid => e
    @chapter = e.record
    render :new, status: :unprocessable_entity
  end

  def update
    chapter = @work.chapters.find(params[:id])
    if reorder_request?
      reorder_chapter!(chapter, params.dig(:chapter, :position).to_i)
      redirect_to params[:return_to].presence || work_path(@work), notice: "챕터 순서를 변경했습니다."
      return
    end

    chapter.update!(chapter_params)
    redirect_to edit_work_chapter_path(@work, chapter), notice: "챕터를 저장했습니다."
  rescue ActiveRecord::RecordInvalid => e
    @chapter = e.record
    render :edit, status: :unprocessable_entity
  end

  def destroy
    @work.chapters.find(params[:id]).soft_delete!
    redirect_to edit_work_path(@work), notice: "챕터를 삭제했습니다."
  end

  private

  def set_work
    @work = Work.active.find(params[:work_id])
  end

  def require_work_management
    return if WorkAccessPolicy.new(current_user, @work).manage?

    redirect_to works_path, alert: "작품을 수정할 권한이 없습니다."
  end

  def reject_short_form_chapter_management
    redirect_to edit_work_path(@work), alert: "단문은 챕터를 직접 관리하지 않습니다." if @work.short_form?
  end

  def chapter_params
    params.require(:chapter).permit(:title)
  end

  def chapter_create_params
    chapter_params.merge(position: @work.chapters.count + 1)
  end

  def reorder_request?
    params.dig(:chapter, :position).present? && params.dig(:chapter, :title).blank?
  end

  def reorder_chapter!(chapter, requested_position)
    chapters = @work.chapters.order(:position).to_a
    reordered = reorder_records(chapters, chapter, requested_position)

    ActiveRecord::Base.transaction do
      reordered.each_with_index { |record, index| record.update_columns(position: -(index + 1)) }
      reordered.each_with_index { |record, index| record.update!(position: index + 1) }
    end
  end

  def reorder_records(records, record, requested_position)
    records.delete(record)
    index = requested_position.clamp(1, records.size + 1) - 1
    records.insert(index, record)
  end
end
