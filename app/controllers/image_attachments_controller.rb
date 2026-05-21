class ImageAttachmentsController < ApplicationController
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

  def attachment_public_or_readable?(attachment)
    return false unless attachment.active?
    return true if attachment.work.blank?

    WorkAccessPolicy.new(current_user, attachment.work).read?
  end
end
