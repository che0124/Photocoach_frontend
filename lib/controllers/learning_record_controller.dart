import 'package:flutter/material.dart';
import 'package:photo_coach/services/learning_record_service.dart';
import 'package:photo_coach/models/feedback.dart';

class LearningRecordController extends ChangeNotifier {
  LearningRecordController({required this.learningRecordService});
  final LearningRecordService learningRecordService;

  bool isLoading = false;
  String? error;
  List<FeedbackRecord> records = [];

  Future<void> load({String? dateFrom, String? dateTo}) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      records = await learningRecordService.fetchRecords(dateFrom: dateFrom, dateTo: dateTo);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> generateWeeklySummary() async {
    return learningRecordService.generateWeeklySummary();
  }

  /// 依日期分組，供時間軸使用
  Map<DateTime, List<FeedbackRecord>> groupedByDate() {
    final map = <DateTime, List<FeedbackRecord>>{};
    for (final r in records) {
      final d = DateTime(r.createdAt.year, r.createdAt.month, r.createdAt.day);
      map.putIfAbsent(d, () => []).add(r);
    }
    final sortedKeys = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (final k in sortedKeys) k: map[k]!};
  }
}
