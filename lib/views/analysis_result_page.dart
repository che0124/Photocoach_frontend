import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_coach/controllers/analyze_controller.dart';
import 'package:photo_coach/constants/technique_icons.dart';
import 'package:provider/provider.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

class AnalysisResultPage extends StatefulWidget {
  const AnalysisResultPage({super.key, this.onStartPractice});
  final VoidCallback? onStartPractice;

  @override
  State<AnalysisResultPage> createState() => _AnalysisResultPageState();
}

class _AnalysisResultPageState extends State<AnalysisResultPage> {
  double? _parseScore(dynamic v) {
    if (v == null) return null;
    final s = v.toString();
    final num? n = num.tryParse(s);
    if (n == null) return null;
    return n <= 1 ? (n * 100) : n.toDouble();
  }

  void _defaultStartPractice() {
    Navigator.pushNamed(context, '/task/quick');
  }

  @override
  Widget build(BuildContext context) {
    final analyzeController = context.watch<AnalyzeController>();
    final score = _parseScore(analyzeController.score);
    final onStartPractice = widget.onStartPractice ?? _defaultStartPractice;

    return Scaffold(
      appBar: AppBar(title: const Text('分析回饋')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPhotoPreviewSection(analyzeController.analyzedImage!),
            const SizedBox(height: 16),
            _buildScoreCard(score, context),
            const SizedBox(height: 16),
            _buildTagButtons(analyzeController.techniques),
            const SizedBox(height: 16),
            _buildPersonalizedSuggestionCard(
              context: context,
              summary: analyzeController.summary ?? '',
              nextActions: analyzeController.nextActions,
              onStartPractice: onStartPractice,
            ),
            const SizedBox(height: 16),
            ExpansionTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: const Text('更多洞察'),
              childrenPadding: const EdgeInsets.only(bottom: 12, left: 12, right: 12),
              children: [
                _InsightTile('📸 拍攝亮點', analyzeController.highlight ?? '尚未分析'),
                _InsightTile('🎯 改進建議', analyzeController.suggestion ?? '尚未分析'),
                _InsightTile('🧠 學習提示', analyzeController.tip ?? '尚未分析'),
                _InsightTile('💡 任務挑戰', analyzeController.challenge ?? '尚未分析'),
              ],
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {/* TODO: 儲存到學習紀錄 */},
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('存到學習紀錄'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {/* TODO: 再分析一張 */},
                  icon: const Icon(Icons.repeat),
                  label: const Text('再分析一張'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoPreviewSection(File imageFile) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(imageFile),
              ),
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          imageFile,
          height: 180,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildScoreCard(double? score, BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('AI 評分', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              Text(score != null ? '${score.clamp(0, 100).round()} / 100' : '—',
                  style: Theme.of(context).textTheme.titleMedium),
            ]),
            const SizedBox(height: 8),
            if (score != null)
              LinearProgressIndicator(value: (score.clamp(0, 100)) / 100.0),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalizedSuggestionCard({
    required BuildContext context,
    required String summary,
    required List<String> nextActions,
    required VoidCallback onStartPractice,
  }) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.auto_awesome, size: 20),
            const SizedBox(width: 8),
            Text('您的專屬建議', style: Theme.of(context).textTheme.titleMedium),
          ]),
          const SizedBox(height: 8),
          Text(summary),
          const SizedBox(height: 12),
          if (nextActions.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('下一步（5–10 分鐘）', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 6),
                ...nextActions.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Icon(Icons.check_circle_outline, size: 18),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(a)),
                      ]),
                    )),
              ],
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onStartPractice,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('開始練習'),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildTagButtons(List<dynamic> tagsFromAnalysis) {
    final List<Widget> tagWidgets = [];
    for (final tag in tagsFromAnalysis) {
      if (techniqueIcons.containsKey(tag)) {
        tagWidgets.add(_TagButton(label: tag, icon: techniqueIcons[tag]!));
      }
    }
    return tagWidgets.isNotEmpty
        ? Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.start,
            children: tagWidgets,
          )
        : const Text("未偵測到攝影技巧", style: TextStyle(color: Colors.grey));
  }
}

class _InsightTile extends StatelessWidget {
  final String title;
  final dynamic value;
  const _InsightTile(this.title, this.value);

  @override
  Widget build(BuildContext context) {
    final text = (value is String && value.toString().trim().isNotEmpty) ? value.toString() : null;
    if (text == null) return const SizedBox.shrink();
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      leading: const Icon(Icons.info_outline),
      title: Text(title, style: Theme.of(context).textTheme.labelLarge),
      subtitle: Text(text),
    );
  }
}

class _TagButton extends StatelessWidget {
  final String label;
  final IconData icon;

  const _TagButton({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: Colors.grey[200],
          child: Icon(icon, color: Colors.black),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
