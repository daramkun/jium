class WorksController < ApplicationController
  before_action :require_authentication
  before_action :set_work, only: [ :show, :edit, :update, :destroy ]
  before_action :require_work_management, only: [ :show, :edit, :update, :destroy ]

  def index
    @works = current_user.admin? ? Work.includes(:user).latest : current_user.works.latest
  end

  def show
    redirect_to edit_work_path(@work)
  end

  def new
    @work = current_user.works.new(work_type: :short_form, visibility: :private_visibility)
  end

  def create
    @work = current_user.works.new(work_params)

    ActiveRecord::Base.transaction do
      @work.save!
      WorkInitializer.ensure_default_structure!(@work)
      TagList.apply(@work, params[:tag_names])
      attach_cover_if_present!
      WorkRevisionRecorder.record!(work: @work, user: current_user, summary: "작품 생성", changed_fields: %i[title tags cover content])
    end

    redirect_to edit_work_path(@work), notice: "작품을 만들었습니다."
  rescue ActiveRecord::RecordInvalid, ArgumentError => e
    @work.errors.add(:base, e.message) if e.is_a?(ArgumentError)
    render :new, status: :unprocessable_entity
  end

  def edit
    @tag_names = @work.tags.order(:name).pluck(:name).join(", ")
  end

  def update
    ActiveRecord::Base.transaction do
      @work.update!(work_params)
      TagList.apply(@work, params[:tag_names])
      attach_cover_if_present!
      update_primary_content!
      WorkRevisionRecorder.record!(work: @work, user: current_user, summary: "작품 저장", changed_fields: changed_fields)
    end

    redirect_to edit_work_path(@work), notice: "작품을 저장했습니다."
  rescue ActiveRecord::RecordInvalid, ArgumentError => e
    @work.errors.add(:base, e.message) if e.is_a?(ArgumentError)
    @tag_names = params[:tag_names]
    render :edit, status: :unprocessable_entity
  end

  def destroy
    @work.destroy!
    redirect_to works_path, notice: "작품을 삭제했습니다."
  end

  private

  def set_work
    @work = Work.find(params[:id])
  end

  def require_work_management
    return if WorkAccessPolicy.new(current_user, @work).manage?

    redirect_to works_path, alert: "작품을 수정할 권한이 없습니다."
  end

  def work_params
    params.require(:work).permit(:title, :work_type, :visibility, :status)
  end

  def attach_cover_if_present!
    return if params[:cover].blank?

    ImageAttachmentCreator.create_cover!(user: current_user, work: @work, upload: params[:cover])
  end

  def update_primary_content!
    return if params[:body].nil?

    WorkInitializer.ensure_default_structure!(@work)
    page = @work.primary_page
    block = page.content_blocks.order(:position).first || page.content_blocks.build(block_type: :paragraph, position: 1)
    block.update!(body: params[:body])
  end

  def changed_fields
    fields = %i[title tags cover content]
    fields << :visibility if params.dig(:work, :visibility).present?
    fields
  end
end
