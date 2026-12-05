import 'dart:convert';
import 'dart:io';

/// Shared OpenRouter transport for the decision and LLM services.
/// Key comes from .env via `--dart-define-from-file=.env`.
class OpenRouter {
  static const _apiKey = String.fromEnvironment('OPENROUTER_API_KEY');
  static final _base = Uri.parse('https://openrouter.ai/api/');

  final _http = HttpClient()..connectionTimeout = const Duration(seconds: 10);

  bool get configured => _apiKey.isNotEmpty;

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, Object?> body, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final req = await _http.postUrl(_base.resolve(path));
    req.headers
      ..set(HttpHeaders.authorizationHeader, 'Bearer $_apiKey')
      ..contentType = ContentType.json;
    req.write(jsonEncode(body));
    final res = await req.close().timeout(timeout);
    final text = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200) {
      // Status only: the body can echo the request, which holds notification text.
      throw HttpException('OpenRouter $path returned ${res.statusCode}');
    }
    return jsonDecode(text) as Map<String, dynamic>;
  }
}
