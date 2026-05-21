class ImageUploadValidator
  MAX_BYTES = 2.megabytes
  ALLOWED_CONTENT_TYPES = %w[image/jpeg image/png image/webp image/heif image/avif].freeze
  SIGNATURES = {
    "image/jpeg" => [ "\xFF\xD8\xFF".b ],
    "image/png" => [ "\x89PNG\r\n\x1A\n".b ],
    "image/webp" => [ "RIFF".b ],
    "image/heif" => [ "ftypheic".b, "ftypheix".b, "ftyphevc".b, "ftypmif1".b ],
    "image/avif" => [ "ftypavif".b, "ftypavis".b ]
  }.freeze

  Result = Data.define(:valid?, :error)

  def self.call(upload)
    return Result.new(valid?: false, error: "이미지 파일을 선택해 주세요.") if upload.blank?
    return Result.new(valid?: false, error: "이미지는 2MB 이하만 업로드할 수 있습니다.") if upload.size > MAX_BYTES
    return Result.new(valid?: false, error: "지원하지 않는 이미지 형식입니다.") unless ALLOWED_CONTENT_TYPES.include?(upload.content_type)
    return Result.new(valid?: false, error: "파일 내용이 MIME 타입과 일치하지 않습니다.") unless signature_matches?(upload)

    Result.new(valid?: true, error: nil)
  end

  def self.signature_matches?(upload)
    upload.rewind if upload.respond_to?(:rewind)
    header = upload.read(32).to_s.b
    upload.rewind if upload.respond_to?(:rewind)

    SIGNATURES.fetch(upload.content_type).any? do |signature|
      upload.content_type.in?(%w[image/heif image/avif]) ? header.include?(signature) : header.start_with?(signature)
    end
  end
end
