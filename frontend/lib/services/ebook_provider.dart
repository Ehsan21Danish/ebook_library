import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/ebook.dart';
import 'api_service.dart';

enum LoadState { initial, loading, loaded, empty, error }

/// Central state holder for the library screen: what's loaded, whether a
/// search/sort is active, and the loading/empty/error status the UI reacts to.
class EbookProvider extends ChangeNotifier {
  EbookProvider({ApiService? apiService}) : _api = apiService ?? ApiService();

  final ApiService _api;

  List<Ebook> _ebooks = [];
  LoadState _state = LoadState.initial;
  String? _errorMessage;
  String _searchQuery = '';
  String _sort = 'recent';
  bool _isUploading = false;
  String? _uploadError;

  List<Ebook> get ebooks => _ebooks;
  LoadState get state => _state;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get sort => _sort;
  bool get isUploading => _isUploading;
  String? get uploadError => _uploadError;

  Future<void> loadLibrary() async {
    _state = LoadState.loading;
    notifyListeners();

    try {
      final results = _searchQuery.isEmpty
          ? await _api.fetchEbooks(sort: _sort)
          : await _api.searchEbooks(_searchQuery, sort: _sort);

      _ebooks = results;
      _state = results.isEmpty ? LoadState.empty : LoadState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = LoadState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> search(String query) async {
    _searchQuery = query;
    await loadLibrary();
  }

  Future<void> changeSort(String sort) async {
    _sort = sort;
    await loadLibrary();
  }

  Future<bool> upload({required String title, String? author, required File file}) async {
    _isUploading = true;
    _uploadError = null;
    notifyListeners();

    try {
      final created = await _api.uploadEbook(title: title, author: author, file: file);
      _ebooks = [created, ..._ebooks];
      _state = LoadState.loaded;
      return true;
    } catch (e) {
      _uploadError = e.toString();
      return false;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  Future<bool> delete(Ebook ebook) async {
    final previous = List<Ebook>.from(_ebooks);
    _ebooks.removeWhere((e) => e.id == ebook.id);
    _state = _ebooks.isEmpty ? LoadState.empty : LoadState.loaded;
    notifyListeners();

    try {
      await _api.deleteEbook(ebook.id);
      return true;
    } catch (e) {
      // Roll back on failure so the UI doesn't lie about what's on the server.
      _ebooks = previous;
      _state = LoadState.loaded;
      _errorMessage = 'Could not delete "${ebook.title}": $e';
      notifyListeners();
      return false;
    }
  }

  ApiService get apiService => _api;
}
