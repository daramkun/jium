require "aws-sdk-s3"

class ImageStorage::S3
  def store(upload, key:)
    upload.rewind if upload.respond_to?(:rewind)
    client.put_object(bucket:, key:, body: upload.read, content_type: upload.content_type)
    upload.rewind if upload.respond_to?(:rewind)
    key
  end

  def delete(key)
    client.delete_object(bucket:, key:)
  end

  private

  def client
    @client ||= Aws::S3::Client.new(
      region: ENV.fetch("JIUM_S3_REGION", "us-east-1"),
      endpoint: ENV["JIUM_S3_ENDPOINT"],
      access_key_id: ENV["JIUM_S3_ACCESS_KEY_ID"],
      secret_access_key: ENV["JIUM_S3_SECRET_ACCESS_KEY"],
      force_path_style: ENV.fetch("JIUM_S3_FORCE_PATH_STYLE", "true") == "true"
    )
  end

  def bucket
    ENV.fetch("JIUM_S3_BUCKET")
  end
end
