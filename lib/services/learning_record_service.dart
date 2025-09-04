import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:photo_coach/models/feedback.dart';

class LearningRecordService {
  final String baseUrl;
  final String? token;
  const LearningRecordService({required this.baseUrl, this.token});

  Map<String, String> _headers() => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  /// 列出學習紀錄（可加上 date_from/date_to）
  Future<List<FeedbackRecord>> fetchRecords({
    String? dateFrom,
    String? dateTo,
  }) async {
    final uri = Uri.parse('$baseUrl/learning/records').replace(
      queryParameters: {
        if (dateFrom != null) 'date_from': dateFrom,
        if (dateTo != null) 'date_to': dateTo,
      },
    );
    final res = await http.get(uri, headers: _headers());
    if (res.statusCode != 200) {
      throw Exception('載入學習紀錄失敗：${res.statusCode} ${res.body}');
    }
    final list = json.decode(res.body) as List;
    return list
        .map((e) => FeedbackRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 觸發週回顧（若達門檻後端會存一筆 FeedbackMemory 並回傳摘要）
  Future<String?> generateWeeklySummary() async {
    final uri = Uri.parse('$baseUrl/learning/weekly/summary');
    final res = await http.post(uri, headers: _headers());
    if (res.statusCode == 200) {
      final j = json.decode(res.body) as Map<String, dynamic>;
      return j['summary'] as String?;
    }
    // 例如 204 或自訂訊息
    return null;
  }
}
