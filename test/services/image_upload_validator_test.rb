require "test_helper"

class ImageUploadValidatorTest < ActiveSupport::TestCase
  test "accepts allowed png with matching signature" do
    upload = uploaded_file("\x89PNG\r\n\x1A\npayload", "image/png", "cover.png")

    result = ImageUploadValidator.call(upload)

    assert_predicate result, :valid?
  end

  test "rejects mime type mismatch" do
    upload = uploaded_file("not a png", "image/png", "cover.png")

    result = ImageUploadValidator.call(upload)

    assert_not result.valid?
    assert_equal "파일 내용이 MIME 타입과 일치하지 않습니다.", result.error
  end

  test "creates cover attachment through local storage" do
    user = create_user(email: "author@example.com")
    work = create_work(user:, title: "Covered")
    upload = uploaded_file("\x89PNG\r\n\x1A\npayload", "image/png", "cover.png")

    assert_difference -> { ImageAttachment.count }, 1 do
      ImageAttachmentCreator.create_cover!(user:, work:, upload:)
    end

    assert_predicate work.reload.cover_image_attachment, :cover?
    assert_path_exists Rails.root.join("storage", "images", work.cover_image_attachment.storage_key)
  end

  private

  def uploaded_file(content, content_type, filename)
    tempfile = Tempfile.new(filename)
    tempfile.binmode
    tempfile.write(content.b)
    tempfile.rewind

    ActionDispatch::Http::UploadedFile.new(tempfile:, filename:, type: content_type)
  end
end
