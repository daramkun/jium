require "fileutils"

class ImageStorage::Local
  ROOT = Rails.root.join("storage", "images")

  def store(upload, key:)
    FileUtils.mkdir_p(ROOT.expand_path)
    path = path_for(key)
    FileUtils.mkdir_p(path.dirname)
    upload.rewind if upload.respond_to?(:rewind)
    File.binwrite(path, upload.read)
    upload.rewind if upload.respond_to?(:rewind)
    key
  end

  def delete(key)
    FileUtils.rm_f(path_for(key))
  end

  private

  def path_for(key)
    root = ROOT.expand_path
    path = root.join(key).expand_path
    return path if path.to_s.start_with?("#{root}/")

    raise ArgumentError, "invalid storage key"
  end
end
