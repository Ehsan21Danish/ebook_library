import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ebook_library/models/ebook.dart';
import 'package:ebook_library/widgets/ebook_card.dart';
import 'package:ebook_library/widgets/empty_state.dart';

const testEbook = Ebook(
  id: 1,
  title: 'The Pragmatic Programmer',
  author: 'David Thomas',
  fileType: 'application/pdf',
  downloadUrl: '/api/ebooks/1/download',
);

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('EbookCard', () {
    testWidgets('renders title and author on a placeholder cover', (tester) async {
      await tester.pumpWidget(wrap(
        EbookCard(ebook: testEbook, width: 110, onTap: () {}, onDelete: () {}),
      ));

      expect(find.text('The Pragmatic Programmer'), findsOneWidget);
      expect(find.text('David Thomas'), findsOneWidget);
    });

    testWidgets('calls onTap when the cover is tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(wrap(
        EbookCard(
          ebook: testEbook,
          width: 110,
          onTap: () => tapped = true,
          onDelete: () {},
        ),
      ));

      await tester.tap(find.byType(EbookCard));
      expect(tapped, isTrue);
    });

    testWidgets('long press shows Open and Delete actions', (tester) async {
      await tester.pumpWidget(wrap(
        EbookCard(ebook: testEbook, width: 110, onTap: () {}, onDelete: () {}),
      ));

      await tester.longPress(find.byType(EbookCard));
      await tester.pumpAndSettle();

      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });
  });

  group('EmptyState', () {
    testWidgets('shows "shelf is empty" copy and an upload button by default', (tester) async {
      await tester.pumpWidget(wrap(EmptyState(onUpload: () {})));

      expect(find.text('Your shelf is empty'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Upload an ebook'), findsOneWidget);
    });

    testWidgets('shows "no matches" copy for a search result with no upload button', (tester) async {
      await tester.pumpWidget(wrap(const EmptyState(isSearchResult: true)));

      expect(find.text('No ebooks match your search'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
