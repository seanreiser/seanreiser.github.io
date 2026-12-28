# Binary images stored as base64 text, decoded at build time.
# The publishing route cannot push binary files, so an image lives in
# _encoded_images/ as <name>.b64.01, <name>.b64.02, ... text chunks.
# This generator decodes each set and writes images/<name> into the
# built site. When a binary upload route exists, replace the chunks
# with the real file under images/ and delete the chunks.
require "base64"

module EncodedImages
  class EncodedImageFile < Jekyll::StaticFile
    def initialize(site, dir, name, bytes)
      super(site, site.source, dir, name)
      @bytes = bytes
    end

    def write(dest)
      dest_path = destination(dest)
      FileUtils.mkdir_p(File.dirname(dest_path))
      File.binwrite(dest_path, @bytes)
      true
    end
  end

  class Generator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      dir = File.join(site.source, "_encoded_images")
      return unless File.directory?(dir)

      groups = Dir.glob(File.join(dir, "*.b64.*")).group_by do |path|
        File.basename(path).sub(/\.b64\.\d+\z/, "")
      end
      groups.each do |name, chunks|
        encoded = chunks.sort.map { |path| File.read(path) }.join
        bytes = Base64.decode64(encoded)
        site.static_files << EncodedImageFile.new(site, "images", name, bytes)
      end
    end
  end
end
