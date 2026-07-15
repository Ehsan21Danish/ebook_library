# Plain-Ruby serializer (no extra gem needed) so the JSON shape returned to
# Flutter is explicit and easy to reason about.
class EbookSerializer
  def initialize(ebook)
    @ebook = ebook
  end

  def as_json(view: :list)
    base = {
      id: ebook.id,
      title: ebook.title,
      author: ebook.author,
      file_type: ebook.file_type,
      file_name: ebook.file_name,
      file_size: ebook.file_size,
      uploaded_at: ebook.uploaded_at,
      cover_url: cover_url,
      download_url: download_url
    }

    view == :detail ? base.merge(read_url: read_url) : base
  end

  private

  attr_reader :ebook

  def cover_url
    return nil unless ebook.cover_image.attached?

    Rails.application.routes.url_helpers.rails_blob_path(ebook.cover_image, only_path: true)
  end

  def download_url
    "/api/ebooks/#{ebook.id}/download"
  end

  # A direct, signed URL the Flutter PDF viewer can stream from without
  # forcing a "Save As" download prompt (unlike the /download endpoint,
  # which sets Content-Disposition: attachment).
  def read_url
    return nil unless ebook.file.attached?

    Rails.application.routes.url_helpers.rails_blob_path(ebook.file, only_path: true)
  end
end
