import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_pref.dart';

class UserPrefService {
  final String baseUrl;
  final String? token;

  UserPrefService({required this.baseUrl, required this.token});

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  Future<void> savePreference(UserPref pref) async {
    final response = await http.post(
      Uri.parse('$baseUrl/preference'),
      headers: _headers(),
      body: jsonEncode(pref.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('偏好設定儲存失敗: ${response.body}');
    }
  }
}
