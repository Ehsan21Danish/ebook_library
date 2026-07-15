/// Mirrors the JSON shape returned by EbookSerializer on the Rails side.
class Ebook {
  final int id;
  final String title;
  final String? author;
  final String? fileType;
  final String? fileName;
  final int? fileSize;
  final DateTime? uploadedAt;
  final String? coverUrl;
  final String downloadUrl;
  final String? readUrl;

  const Ebook({
    required this.id,
    required this.title,
    this.author,
    this.fileType,
    this.fileName,
    this.fileSize,
    this.uploadedAt,
    this.coverUrl,
    required this.downloadUrl,
    this.readUrl,
  });

  factory Ebook.fromJson(Map<String, dynamic> json) {
    return Ebook(
      id: json['id'] as int,
      title: json['title'] as String? ?? 'Untitled',
      author: json['author'] as String?,
      fileType: json['file_type'] as String?,
      fileName: json['file_name'] as String?,
      fileSize: json['file_size'] as int?,
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.tryParse(json['uploaded_at'] as String)
          : null,
      coverUrl: json['cover_url'] as String?,
      downloadUrl: json['download_url'] as String? ?? '',
      readUrl: json['read_url'] as String?,
    );
  }

  bool get isPdf => fileType == 'application/pdf';
  bool get isEpub => fileType == 'application/epub+zip';

  String get fileSizeLabel {
    if (fileSize == null) return '';
    final kb = fileSize! / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(0)} KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }
}
