import 'package:flutter/material.dart';

class PersonalizedFeedbackPage extends StatelessWidget {
  final Map<String, dynamic> feedback;
  final VoidCallback onStartPractice;

  const PersonalizedFeedbackPage({
    super.key,
    required this.feedback,
    required this.onStartPractice,
  });

  double? _parseScore(dynamic v) {
    if (v == null) return null;
    final s = v.toString();
    final num? n = num.tryParse(s);
    if (n == null) return null;
    return n <= 1 ? (n * 100) : n.toDouble(); // 同時相容 0~1 與 0~100
  }

  @override
  Widget build(BuildContext context) {
    final score = _parseScore(feedback['score']);
    final techniques =
        (feedback['techniques'] as List?)?.map((e) => e.toString()).toList() ?? <String>[];
    final focusTechs =
        (feedback['focus_techniques'] as List?)?.map((e) => e.toString()).toList() ?? <String>[];
    final summary = (feedback['summary'] as String?) ??
        (feedback['suggestion'] as String?) ??
        '已為你生成個人化建議。';
    final nextActions =
        (feedback['next_actions'] as List?)?.map((e) => e.toString()).toList() ?? <String>[];

    final hasLegacy =
        (feedback['highlight'] ?? feedback['suggestion'] ?? feedback['tip'] ?? feedback['challenge']) != null;

    return Scaffold(
      appBar: AppBar(title: const Text('分析回饋')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // 1) 分數 + 關鍵技巧摘要
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('AI 評分', style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  Text(score != null ? '${score.round()} / 100' : '—', style: Theme.of(context).textTheme.titleMedium),
                ]),
                const SizedBox(height: 8),
                if (score != null) LinearProgressIndicator(value: (score.clamp(0, 100)) / 100.0),
                if (techniques.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: techniques.take(3).map((t) => Chip(label: Text(t))).toList(),
                  ),
                ],
              ]),
            ),
          ),

          const SizedBox(height: 16),

          // 2) 個人化建議（主角）
          Card(
            color: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.auto_awesome, size: 20),
                  const SizedBox(width: 8),
                  Text('你的專屬建議', style: Theme.of(context).textTheme.titleMedium),
                ]),
                const SizedBox(height: 8),
                Text(summary),

                const SizedBox(height: 12),
                if (nextActions.isNotEmpty)
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                  ]),

                if (focusTechs.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: focusTechs.map((t) => InputChip(label: Text(t), onPressed: () {})).toList(),
                  ),
                ],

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
          ),

          const SizedBox(height: 16),

          // 3) 更多洞察（把舊四格放這裡，沒有就不顯示）
          if (hasLegacy)
            ExpansionTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: const Text('更多洞察'),
              childrenPadding: const EdgeInsets.only(bottom: 12, left: 12, right: 12),
              children: [
                _InsightTile('亮點', feedback['highlight']),
                _InsightTile('建議', feedback['suggestion']),
                _InsightTile('Tip', feedback['tip']),
                _InsightTile('挑戰', feedback['challenge']),
              ],
            ),

          const SizedBox(height: 8),

          // 次要動作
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
        ]),
      ),
    );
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
