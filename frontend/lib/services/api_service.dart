import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/ebook.dart';

/// Thin wrapper around the Rails JSON API. Kept dependency-free (raw `http`)
/// so it's easy to read and to swap out in tests via a base URL override.
class ApiService {
  ApiService({String? baseUrl}) : baseUrl = baseUrl ?? _defaultBaseUrl();

  final String baseUrl;

  /// Android emulators can't reach `localhost` on the host machine — they
  /// need 10.0.2.2. iOS simulator and web/desktop can use localhost directly.
  /// Override via `--dart-define=API_BASE_URL=...` for a real device or a
  /// deployed backend.
  static String _defaultBaseUrl() {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) return override;
    if (Platform.isAndroid) return 'http://10.0.2.2:3000';
    return 'http://localhost:3000';
  }

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Future<List<Ebook>> fetchEbooks({String sort = 'recent'}) async {
    final res = await http.get(_uri('/api/ebooks', {'sort': sort}));
    _ensureOk(res);
    final List data = jsonDecode(res.body) as List;
    return data.map((e) => Ebook.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Ebook>> searchEbooks(String query, {String sort = 'recent'}) async {
    final res = await http.get(_uri('/api/ebooks/search', {'q': query, 'sort': sort}));
    _ensureOk(res);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final List results = body['results'] as List;
    return results.map((e) => Ebook.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Ebook> uploadEbook({
    required String title,
    String? author,
    required File file,
  }) async {
    final request = http.MultipartRequest('POST', _uri('/api/ebooks'))
      ..fields['ebook[title]'] = title
      ..fields['ebook[author]'] = author ?? ''
      ..files.add(await http.MultipartFile.fromPath('ebook[file]', file.path));

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);

    if (res.statusCode == 422) {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final messages = (body['messages'] as List?)?.join(', ') ?? 'Upload failed';
      throw ApiException(messages);
    }
    _ensureOk(res, okStatuses: const [200, 201]);
    return Ebook.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> deleteEbook(int id) async {
    final res = await http.delete(_uri('/api/ebooks/$id'));
    if (res.statusCode != 204) {
      throw ApiException('Could not delete ebook (status ${res.statusCode})');
    }
  }

  /// Downloads the raw bytes for an ebook so the caller can save them locally.
  Future<List<int>> downloadEbookBytes(Ebook ebook) async {
    final res = await http.get(_uri(ebook.downloadUrl));
    _ensureOk(res);
    return res.bodyBytes;
  }

  String absoluteUrl(String pathOrUrl) {
    if (pathOrUrl.startsWith('http')) return pathOrUrl;
    return '$baseUrl$pathOrUrl';
  }

  void _ensureOk(http.Response res, {List<int> okStatuses = const [200]}) {
    if (!okStatuses.contains(res.statusCode)) {
      throw ApiException('Request failed (status ${res.statusCode}): ${res.body}');
    }
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
