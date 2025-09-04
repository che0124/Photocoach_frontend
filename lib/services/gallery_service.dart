import 'package:http/http.dart' as http;
import 'dart:convert';

class GalleryService {
  final String baseUrl;
  final String? token;

  GalleryService({required this.baseUrl, this.token});

  /// 建立基本 headers
  Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<String>> fetchImages() async {
    final response = await http.get(
      Uri.parse('$baseUrl/photo/gallery'),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => item['image_url'] as String).toList();
    } else {
      throw Exception('無法載入圖片');
    }
  }
}
