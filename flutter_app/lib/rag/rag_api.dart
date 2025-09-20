import 'dart:convert';
import 'package:http/http.dart' as http;

class RagApi {
  final String baseUrl;
  RagApi(this.baseUrl);

  Future<Map<String, dynamic>> query(
    String text, {
    double? lat,
    double? lng,
    String? languageCode,
  }) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/rag/query'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'text': text,
        'lat': lat,
        'lng': lng,
        'language_code': languageCode ?? 'en',
      }),
    );

    if (resp.statusCode != 200) {
      throw Exception('RAG error ${resp.statusCode}: ${resp.body}');
    }

    return jsonDecode(resp.body) as Map<String, dynamic>;
  }
}
