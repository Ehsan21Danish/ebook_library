class Ebook < ApplicationRecord
  ALLOWED_CONTENT_TYPES = %w[application/pdf application/epub+zip].freeze
  MAX_FILE_SIZE = 100.megabytes

  has_one_attached :file
  has_one_attached :cover_image

  validates :title, presence: true, length: { maximum: 255 }
  validates :author, length: { maximum: 255 }, allow_blank: true
  validate :file_must_be_present
  validate :file_type_must_be_supported
  validate :file_size_must_be_within_limit

  before_validation :derive_metadata_from_file, on: :create

  scope :search_by, ->(query) {
    return all if query.blank?

    sanitized = "%#{query.strip.downcase}%"
    where(
      "LOWER(title) LIKE :q OR LOWER(author) LIKE :q OR LOWER(file_name) LIKE :q",
      q: sanitized
    )
  }

  scope :sorted, ->(sort_param) {
    case sort_param
    when "title" then order(Arel.sql("LOWER(title) ASC"))
    when "author" then order(Arel.sql("LOWER(author) ASC"))
    else order(created_at: :desc)
    end
  }

  def file_type
    file.attached? ? file.content_type : nil
  end

  private

  def derive_metadata_from_file
    return unless file.attached?

    self.file_name ||= file.filename.to_s
    self.file_size = file.byte_size
    self.uploaded_at ||= Time.current
  end

  def file_must_be_present
    errors.add(:file, "must be attached") unless file.attached?
  end

  def file_type_must_be_supported
    return unless file.attached?

    unless ALLOWED_CONTENT_TYPES.include?(file.content_type)
      errors.add(:file, "must be a PDF or EPUB (got #{file.content_type})")
    end
  end

  def file_size_must_be_within_limit
    return unless file.attached?

    if file.byte_size > MAX_FILE_SIZE
      errors.add(:file, "is too large (max #{MAX_FILE_SIZE / 1.megabyte}MB)")
    end
  end
end
