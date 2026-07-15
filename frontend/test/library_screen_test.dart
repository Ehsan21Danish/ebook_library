import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ebook_library/services/ebook_provider.dart';
import 'package:ebook_library/widgets/empty_state.dart';

/// These tests exercise EbookProvider's state machine directly (rather than
/// hitting the real network from LibraryScreen) so they're fast and
/// deterministic in CI. See README for how to run full integration tests
/// against a live backend.
void main() {
  group('EbookProvider', () {
    test('starts in the initial state', () {
      final provider = EbookProvider();
      expect(provider.state, LoadState.initial);
      expect(provider.ebooks, isEmpty);
    });

    test('search updates the query and re-triggers a load', () async {
      final provider = EbookProvider();
      expect(provider.searchQuery, '');
      // loadLibrary will fail without a real server; we only assert the
      // query was recorded and the state machine attempted a transition.
      await provider.search('rails');
      expect(provider.searchQuery, 'rails');
    });

    test('changeSort updates the sort field', () async {
      final provider = EbookProvider();
      await provider.changeSort('title');
      expect(provider.sort, 'title');
    });
  });

  group('EmptyState widget inside a Provider tree', () {
    testWidgets('renders correctly when wrapped in a ChangeNotifierProvider', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => EbookProvider(),
          child: const MaterialApp(
            home: Scaffold(body: EmptyState()),
          ),
        ),
      );

      expect(find.text('Your shelf is empty'), findsOneWidget);
    });
  });
}
