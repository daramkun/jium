require "fileutils"

class ImageStorage::Local
  ROOT = Rails.root.join("storage", "images")

  def store(upload, key:)
    FileUtils.mkdir_p(ROOT)
    path = ROOT.join(key)
    FileUtils.mkdir_p(path.dirname)
    upload.rewind if upload.respond_to?(:rewind)
    File.binwrite(path, upload.read)
    upload.rewind if upload.respond_to?(:rewind)
    key
  end

  def delete(key)
    FileUtils.rm_f(ROOT.join(key))
  end
end
