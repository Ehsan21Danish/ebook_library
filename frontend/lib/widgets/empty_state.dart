import 'package:flutter/material.dart';

/// Shown when the shelf has zero books — either because the library is
/// genuinely empty, or a search returned nothing.
class EmptyState extends StatelessWidget {
  final bool isSearchResult;
  final VoidCallback? onUpload;

  const EmptyState({super.key, this.isSearchResult = false, this.onUpload});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSearchResult ? Icons.search_off : Icons.auto_stories_outlined,
              size: 72,
              color: Colors.brown.shade200,
            ),
            const SizedBox(height: 16),
            Text(
              isSearchResult ? 'No ebooks match your search' : 'Your shelf is empty',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isSearchResult
                  ? 'Try a different title, author, or file name.'
                  : 'Upload your first PDF or EPUB to start your library.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            if (!isSearchResult && onUpload != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onUpload,
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload an ebook'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shown when a request to the backend fails (offline, 500, etc.).
class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorState({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text('Something went wrong', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
