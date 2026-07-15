import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/ebook.dart';

/// A single "book" on the shelf: a cover image if we have one, otherwise a
/// generated placeholder spine with the title/author, plus a long-press menu.
class EbookCard extends StatelessWidget {
  final Ebook ebook;
  final double width;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const EbookCard({
    super.key,
    required this.ebook,
    required this.width,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: () => _showActions(context),
      child: Container(
        width: width,
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 8,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: ebook.coverUrl != null
            ? CachedNetworkImage(
                imageUrl: ebook.coverUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => const _CoverSkeleton(),
                errorWidget: (_, __, ___) => _PlaceholderCover(ebook: ebook),
              )
            : _PlaceholderCover(ebook: ebook),
      ),
    );
  }

  void _showActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.menu_book),
              title: const Text('Open'),
              onTap: () {
                Navigator.pop(ctx);
                onTap();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete', style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(ctx);
                final confirmed = await _confirmDelete(context);
                if (confirmed) onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this ebook?'),
        content: Text('"${ebook.title}" will be permanently removed. This can\'t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

class _CoverSkeleton extends StatelessWidget {
  const _CoverSkeleton();

  @override
  Widget build(BuildContext context) => Container(color: Colors.brown.shade100);
}

/// Deterministic pseudo-random color per title, so placeholder spines look
/// varied instead of all identical, like a real shelf of unrelated books.
class _PlaceholderCover extends StatelessWidget {
  final Ebook ebook;
  const _PlaceholderCover({required this.ebook});

  static const _palette = [
    Color(0xFF2E5266), Color(0xFF6E2594), Color(0xFF1B512D),
    Color(0xFF8C3B3B), Color(0xFF3D5A80), Color(0xFF6D4C41),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _palette[ebook.title.hashCode.abs() % _palette.length];
    return Container(
      color: color,
      padding: const EdgeInsets.all(10),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.menu_book_rounded, color: Colors.white70, size: 28),
          const SizedBox(height: 8),
          Text(
            ebook.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
          ),
          if (ebook.author != null) ...[
            const SizedBox(height: 4),
            Text(
              ebook.author!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}
