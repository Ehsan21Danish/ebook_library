import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../models/ebook.dart';
import '../services/ebook_provider.dart';

/// In-app reader. PDFs are supported directly via Syncfusion's viewer,
/// streamed straight from the backend's read_url (no local download needed).
/// EPUB files fall back to a "download to read externally" prompt — full
/// in-app EPUB rendering was out of scope for this pass (see README).
class ReaderScreen extends StatefulWidget {
  final Ebook ebook;
  const ReaderScreen({super.key, required this.ebook});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final _pdfController = PdfViewerController();
  bool _isFullScreen = false;
  String get _lastPageKey => 'last_page_${widget.ebook.id}';

  @override
  void initState() {
    super.initState();
    _restoreLastPage();
  }

  Future<void> _restoreLastPage() async {
    final prefs = await SharedPreferences.getInstance();
    final lastPage = prefs.getInt(_lastPageKey);
    if (lastPage != null && lastPage > 0) {
      // Jump after the first layout pass so the document is ready.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pdfController.jumpToPage(lastPage);
      });
    }
  }

  Future<void> _savePage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastPageKey, page);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.ebook.isPdf) {
      return _UnsupportedFormatView(ebook: widget.ebook);
    }

    final api = context.read<EbookProvider>().apiService;
    final url = api.absoluteUrl(widget.ebook.readUrl ?? widget.ebook.downloadUrl);

    return Scaffold(
      appBar: _isFullScreen
          ? null
          : AppBar(
              title: Text(widget.ebook.title, overflow: TextOverflow.ellipsis),
              actions: [
                IconButton(
                  icon: const Icon(Icons.zoom_in),
                  onPressed: () => _pdfController.zoomLevel += 0.25,
                ),
                IconButton(
                  icon: const Icon(Icons.zoom_out),
                  onPressed: () => _pdfController.zoomLevel =
                      (_pdfController.zoomLevel - 0.25).clamp(1.0, 3.0),
                ),
                IconButton(
                  icon: const Icon(Icons.fullscreen),
                  onPressed: () => setState(() => _isFullScreen = true),
                ),
              ],
            ),
      body: GestureDetector(
        onDoubleTap: () => setState(() => _isFullScreen = !_isFullScreen),
        child: SfPdfViewer.network(
          url,
          controller: _pdfController,
          onPageChanged: (details) => _savePage(details.newPageNumber),
          onDocumentLoadFailed: (details) => _showLoadError(details.description),
        ),
      ),
      floatingActionButton: _isFullScreen
          ? FloatingActionButton.small(
              onPressed: () => setState(() => _isFullScreen = false),
              child: const Icon(Icons.fullscreen_exit),
            )
          : null,
    );
  }

  void _showLoadError(String description) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open this PDF: $description')),
      );
    });
  }
}

class _UnsupportedFormatView extends StatelessWidget {
  final Ebook ebook;
  const _UnsupportedFormatView({required this.ebook});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(ebook.title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.menu_book, size: 56, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                'In-app reading for "${ebook.fileType}" isn\'t supported yet.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Download it instead and open it with your preferred EPUB reader.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
