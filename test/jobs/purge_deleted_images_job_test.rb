require "test_helper"

class PurgeDeletedImagesJobTest < ActiveJob::TestCase
  test "purges pending deleted images after grace period" do
    user = create_user(email: "author@example.com")
    attachment = ImageAttachment.create!(
      user:,
      purpose: :body,
      storage_key: "purge-test.webp",
      filename: "purge-test.webp",
      content_type: "image/webp",
      byte_size: 10,
      original_content_type: "image/webp",
      original_byte_size: 10,
      status: :pending_delete,
      deleted_at: 2.days.ago
    )
    path = Rails.root.join("storage", "images", attachment.storage_key)
    FileUtils.mkdir_p(path.dirname)
    File.binwrite(path, "payload")

    PurgeDeletedImagesJob.perform_now

    assert_predicate attachment.reload, :deleted?
    assert_not path.exist?
  end
end
