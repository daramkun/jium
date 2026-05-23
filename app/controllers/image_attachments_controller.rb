class ImageAttachmentsController < ApplicationController
  before_action :require_authentication, only: :create
  before_action :set_editable_work_and_page, only: :create
  before_action :require_work_management, only: :create

  def create
    attachment = ImageAttachmentCreator.create_body_upload!(user: current_user, work: @work, upload: params[:image])

    render json: {
      id: attachment.id,
      url: image_attachment_path(attachment),
      filename: attachment.filename
    }, status: :created
  rescue ArgumentError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def show
    attachment = ImageAttachment.find(params[:id])
    unless attachment_public_or_readable?(attachment)
      redirect_to root_path, alert: "이미지를 볼 권한이 없습니다."
      return
    end

    send_file Rails.root.join("storage", "images", attachment.storage_key),
      type: attachment.content_type,
      disposition: "inline"
  end

  private

  def set_editable_work_and_page
    @work = Work.active.find(params[:work_id])
    @page = @work.pages.find(params[:page_id])
  end

  def require_work_management
    return if WorkAccessPolicy.new(current_user, @work).manage?

    render json: { error: "작품을 수정할 권한이 없습니다." }, status: :forbidden
  end

  def attachment_public_or_readable?(attachment)
    return false unless attachment.active?
    return true if attachment.work.blank?
    return false if attachment.work.deleted?

    WorkAccessPolicy.new(current_user, attachment.work).read?
  end
end
