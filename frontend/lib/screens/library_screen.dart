import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ebook.dart';
import '../services/ebook_provider.dart';
import '../widgets/ebook_shelf.dart';
import '../widgets/empty_state.dart';
import 'reader_screen.dart';
import 'upload_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EbookProvider>().loadLibrary();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      context.read<EbookProvider>().search(value);
    });
  }

  Future<void> _openUpload() async {
    final uploaded = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const UploadScreen()),
    );
    if (uploaded == true && mounted) {
      // Provider already prepends the new ebook locally; nothing else to do.
    }
  }

  void _openReader(Ebook ebook) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReaderScreen(ebook: ebook)),
    );
  }

  Future<void> _handleDelete(Ebook ebook) async {
    final provider = context.read<EbookProvider>();
    final ok = await provider.delete(ebook);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Delete failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4ECE1),
      appBar: AppBar(
        title: const Text('My Ebook Shelf'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            onSelected: (value) => context.read<EbookProvider>().changeSort(value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'recent', child: Text('Recently uploaded')),
              PopupMenuItem(value: 'title', child: Text('Title (A–Z)')),
              PopupMenuItem(value: 'author', child: Text('Author (A–Z)')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search by title, author, or file name',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<EbookProvider>().search('');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: Consumer<EbookProvider>(
              builder: (context, provider, _) {
                switch (provider.state) {
                  case LoadState.initial:
                  case LoadState.loading:
                    return const Center(child: CircularProgressIndicator());
                  case LoadState.error:
                    return ErrorState(
                      message: provider.errorMessage ?? 'Unknown error',
                      onRetry: provider.loadLibrary,
                    );
                  case LoadState.empty:
                    return EmptyState(
                      isSearchResult: provider.searchQuery.isNotEmpty,
                      onUpload: provider.searchQuery.isEmpty ? _openUpload : null,
                    );
                  case LoadState.loaded:
                    return RefreshIndicator(
                      onRefresh: provider.loadLibrary,
                      child: EbookShelf(
                        ebooks: provider.ebooks,
                        onTap: _openReader,
                        onDelete: _handleDelete,
                      ),
                    );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openUpload,
        icon: const Icon(Icons.upload_file),
        label: const Text('Upload'),
      ),
    );
  }
}
