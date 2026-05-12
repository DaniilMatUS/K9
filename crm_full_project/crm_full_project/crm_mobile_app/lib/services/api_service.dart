import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import '../utils/app_constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiService {
  String? token;
  final String baseUrl;

  ApiService({String? baseUrl}) : baseUrl = baseUrl ?? AppConstants.apiBaseUrl;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    // Убираем начальный слеш, если он есть, для корректной работы Uri.resolve
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;

    // Используем Uri.parse(baseUrl).resolve для безопасного соединения путей
    final baseUri = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/');
    final uri = baseUri.resolve(cleanPath);

    return uri.replace(
      // Используем ?.. (null-aware cascade), чтобы код не падал, если query == null
      queryParameters: query?.map((key, value) => MapEntry(key, value?.toString() ?? ''))
        ?..removeWhere((key, value) => value.isEmpty),
    );
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    String message = 'Ошибка запроса';
    try {
      final decoded = jsonDecode(response.body);
      message = decoded['message'] ?? message;
    } catch (_) {}
    throw ApiException(message, response.statusCode);
  }

  Future<dynamic> get(String path, [Map<String, dynamic>? query]) async {
    final response = await http.get(_uri(path, query), headers: _headers);
    return _decode(response);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final response = await http.post(_uri(path), headers: _headers, body: jsonEncode(body));
    return _decode(response);
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final response = await http.put(_uri(path), headers: _headers, body: jsonEncode(body));
    return _decode(response);
  }

  Future<void> delete(String path) async {
    final response = await http.delete(_uri(path), headers: _headers);
    _decode(response);
  }

  Future<String> download(String path, Map<String, dynamic> query, String fileName) async {
    final response = await http.get(_uri(path, query), headers: _headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('Не удалось экспортировать отчёт', response.statusCode);
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(response.bodyBytes);
    await OpenFilex.open(file.path);
    return file.path;
  }
}
