import 'package:flutter/material.dart';
import '../models/ebook.dart';
import 'ebook_card.dart';

/// Renders ebooks in rows sitting on wooden "shelf" strips — a nod to the
/// classic iOS iBooks shelf. Each row holds as many covers as fit the width;
/// a shelf strip is drawn under every row, including the trailing partial one.
class EbookShelf extends StatelessWidget {
  final List<Ebook> ebooks;
  final void Function(Ebook) onTap;
  final void Function(Ebook) onDelete;

  const EbookShelf({
    super.key,
    required this.ebooks,
    required this.onTap,
    required this.onDelete,
  });

  static const double _coverWidth = 110;
  static const double _spacing = 16;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = ((constraints.maxWidth + _spacing) / (_coverWidth + _spacing))
            .floor()
            .clamp(1, 100);
        final rows = <List<Ebook>>[];
        for (var i = 0; i < ebooks.length; i += perRow) {
          rows.add(ebooks.sublist(i, (i + perRow).clamp(0, ebooks.length)));
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          itemCount: rows.length,
          itemBuilder: (context, rowIndex) {
            final row = rows[rowIndex];
            return _ShelfRow(
              books: row,
              coverWidth: _coverWidth,
              spacing: _spacing,
              onTap: onTap,
              onDelete: onDelete,
            );
          },
        );
      },
    );
  }
}

class _ShelfRow extends StatelessWidget {
  final List<Ebook> books;
  final double coverWidth;
  final double spacing;
  final void Function(Ebook) onTap;
  final void Function(Ebook) onDelete;

  const _ShelfRow({
    required this.books,
    required this.coverWidth,
    required this.spacing,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Book covers, aligned along their base like they're standing up.
          SizedBox(
            height: 168,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final book in books)
                  Padding(
                    padding: EdgeInsets.only(right: spacing),
                    child: EbookCard(
                      ebook: book,
                      width: coverWidth,
                      onTap: () => onTap(book),
                      onDelete: () => onDelete(book),
                    ),
                  ),
              ],
            ),
          ),
          // The wooden shelf strip itself, with a subtle 3D lip + shadow.
          Container(
            height: 14,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF9A6B43), Color(0xFF7A4E2C)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
