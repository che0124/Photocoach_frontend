import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../services/analyze_service.dart';

final _logger = Logger();

class AnalyzeController extends ChangeNotifier {
  final AnalyzeService analyzeService;
  AnalyzeController({required this.analyzeService});

  bool isLoading = false;
  String? error;

  // 圖片
  File? analyzedImage;

  // 任務資訊
  String? taskTitle, subtaskContent;

  // 個人化主區塊（從 content_analysis 來）
  int? score;                 // 0~100
  String? summary;            // 一句個人化總結
  List<String> nextActions = []; // 1~2 條可行動步驟

  // 更多洞察（舊四格，仍放 content_analysis 內）
  String? highlight, suggestion, tip, challenge;

  // 偵測技巧（頂層陣列）
  List<String> techniques = [];

  Future<void> analyze(File file, int subtaskId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      analyzedImage = file;
      final imageBytes = await file.readAsBytes();
      final result = await analyzeService.analyzeFeedback(imageBytes, subtaskId);

      _logger.i("分析結果：$result");

      // 任務文案
      taskTitle = result['task_title'] ?? '未提供';
      subtaskContent = result['subtask_content'] ?? '未提供';

      // 解析 content_analysis
      final ca = result['content_analysis'];
      // score：統一為 0~100 的 int
      final rawScore = ca['score'];
      if (rawScore is num) {
        score = rawScore.clamp(0, 100).toInt();
      } else if (rawScore != null) {
        final n = num.tryParse(rawScore.toString());
        score = n?.clamp(0, 100).toInt();
      } else {
        score = null;
      }

      summary     = ca['summary'].trim() ?? '未提供';
      nextActions = ((ca['next_actions'] as List?) ?? []).map((e) => e.toString()).toList();

      // 更多洞察用
      highlight   = ca['highlight']   ?? '未提供';
      suggestion  = ca['suggestion']  ?? '未提供';
      tip         = ca['tip']         ?? '未提供';
      challenge   = ca['challenge']   ?? '未提供';

      // 技巧清單
      techniques = ((result['techniques'] as List?) ?? []).map((e) => e.toString()).toList();

    } catch (e, st) {
      error = "分析過程發生錯誤：$e";
      _logger.e(error, stackTrace: st);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
