class CoverGeneratorsController < ApplicationController
  before_action :require_authentication
  before_action :set_work
  before_action :require_work_management

  def new
    @cover_params = default_cover_params
  end

  def create
    @cover_params = cover_generator_params
    svg = CoverGenerator.call(
      title: @cover_params.fetch(:title),
      background: @cover_params.fetch(:background),
      position: @cover_params.fetch(:position),
      font: @cover_params.fetch(:font)
    )

    ActiveRecord::Base.transaction do
      ImageAttachmentCreator.create_generated_cover!(user: current_user, work: @work, content: svg)
      WorkRevisionRecorder.record!(work: @work, user: current_user, summary: "표지 생성", changed_fields: %i[cover])
    end

    redirect_to edit_work_path(@work), notice: "표지를 만들었습니다."
  rescue KeyError
    @cover_params = default_cover_params.merge(@cover_params || {})
    @error_message = "표지 설정을 확인해 주세요."
    render :new, status: :unprocessable_entity
  end

  private

  def set_work
    @work = Work.active.find(params[:work_id])
  end

  def require_work_management
    return if WorkAccessPolicy.new(current_user, @work).manage?

    redirect_to author_works_path(current_user), alert: "작품을 수정할 권한이 없습니다."
  end

  def cover_generator_params
    params.require(:cover_generator).permit(:title, :background, :position, :font).to_h.symbolize_keys
  end

  def default_cover_params
    {
      title: @work.title,
      background: CoverGenerator::BACKGROUNDS.keys.first,
      position: "middle",
      font: "noto_serif"
    }
  end
end
