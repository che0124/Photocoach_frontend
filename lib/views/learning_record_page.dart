import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:photo_coach/models/feedback.dart';
import 'package:photo_coach/controllers/learning_record_controller.dart';


class LearningRecordPage extends StatefulWidget {
  const LearningRecordPage({super.key});

  @override
  State<LearningRecordPage> createState() => _LearningRecordPageState();
}

class _LearningRecordPageState extends State<LearningRecordPage> {
  @override
  Widget build(BuildContext context) {
    final learningRecordController = Provider.of<LearningRecordController>(context);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('學習紀錄'),
        actions: [
          IconButton(
            tooltip: '重新整理',
            icon: const Icon(Icons.refresh),
            onPressed: () => learningRecordController.load(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onGenerateWeeklySummary,
        icon: const Icon(Icons.auto_awesome),
        label: const Text('AI 週回顧'),
      ),
      body: AnimatedBuilder(
        animation: learningRecordController,
        builder: (context, _) {
          if (learningRecordController.isLoading) return const _LoadingState();
          if (learningRecordController.error != null) return _ErrorState(message: learningRecordController.error!);
          if (learningRecordController.records.isEmpty) return const _EmptyState();

          final grouped = learningRecordController.groupedByDate();

          return RefreshIndicator(
            onRefresh: () => learningRecordController.load(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                _HeaderMotivation(records: learningRecordController.records),
                const SizedBox(height: 16),
                _AIAffirmationCard(records: learningRecordController.records),
                const SizedBox(height: 12),
                for (final entry in grouped.entries) ...[
                  _DateHeader(date: entry.key),
                  const SizedBox(height: 8),
                  for (final r in entry.value) _RecordCard(record: r),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _onGenerateWeeklySummary() async {
    final learningRecordController = Provider.of<LearningRecordController>(context);
    final text = await learningRecordController.generateWeeklySummary();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('AI 週回顧'),
        content: Text(text ?? '這週的紀錄還不夠，先多拍幾張吧！📸'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('好')),
        ],
      ),
    );
  }
}

/// ====== Header：成長感與動力強調 ======
class _HeaderMotivation extends StatelessWidget {
  const _HeaderMotivation({required this.records});
  final List<FeedbackRecord> records;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avgScore = _avg(records.map((e) => e.score ?? 0).toList());

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.primaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.bodyMedium!.copyWith(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AI 陪你一路成長', style: theme.textTheme.titleLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('最近 ${records.length} 次練習 · 平均分數 ${avgScore.toStringAsFixed(0)}',
                style: theme.textTheme.bodyMedium!.copyWith(color: Colors.white70)),
            const SizedBox(height: 12),
            _SkillBars(records: records),
          ],
        ),
      ),
    );
  }

  double _avg(List<int> list) => list.isEmpty ? 0 : list.reduce((a, b) => a + b) / list.length;
}

/// 簡化：以橫條呈現技能分佈平均值（避免引入額外圖表套件）
class _SkillBars extends StatelessWidget {
  const _SkillBars({required this.records});
  final List<FeedbackRecord> records;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avg = _avgSkill();
    return Column(
      children: [
        _SkillBar(label: '構圖', value: avg['composition']!),
        const SizedBox(height: 6),
        _SkillBar(label: '光線', value: avg['lighting']!),
        const SizedBox(height: 6),
        _SkillBar(label: '色彩', value: avg['color']!),
        const SizedBox(height: 6),
        _SkillBar(label: '主體', value: avg['subject']!),
      ],
    );
  }

  Map<String, double> _avgSkill() {
    if (records.isEmpty) {
      return {'composition': 0, 'lighting': 0, 'color': 0, 'subject': 0};
    }
    double c = 0, l = 0, co = 0, s = 0;
    int n = 0;
    for (final r in records) {
      c += r.skill.composition;
      l += r.skill.lighting;
      co += r.skill.color;
      s += r.skill.subject;
      n++;
    }
    return {
      'composition': c / n,
      'lighting': l / n,
      'color': co / n,
      'subject': s / n,
    };
  }
}

class _SkillBar extends StatelessWidget {
  const _SkillBar({required this.label, required this.value});
  final String label;
  final double value; // 0~100

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white)),
            Text(value.toStringAsFixed(0), style: const TextStyle(color: Colors.white70)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (value.clamp(0, 100)) / 100,
            minHeight: 8,
            backgroundColor: Colors.white.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ],
    );
  }
}

/// ====== AI 肯定卡：提升動力的微回饋 ======
class _AIAffirmationCard extends StatelessWidget {
  const _AIAffirmationCard({required this.records});
  final List<FeedbackRecord> records;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final latest = records.isNotEmpty ? records.first : null;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.bolt, color: Colors.amber),
              const SizedBox(width: 8),
              Text('AI 即時鼓勵', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 8),
            Text(latest?.summary ?? '每一次按下快門，都是往更好的自己前進 ✨'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _nextActions(latest).map((t) => Chip(label: Text(t))).toList(),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _nextActions(FeedbackRecord? latest) {
    // 從 content_analysis 提取 next_actions；若後端未拆出，建議加在回傳的 meta 或 content_analysis。
    // 此處示意：若沒有就給預設行動。
    return [
      '今天黃昏再拍 3 張逆光人像',
      '嘗試以三分法取景 5 次',
    ];
  }
}

/// ====== 日期標題 ======
class _DateHeader extends StatelessWidget {
  const _DateHeader({required this.date});
  final DateTime date;
  @override
  Widget build(BuildContext context) {
    final d = '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
    return Text(d, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold));
  }
}

/// ====== 每筆學習紀錄卡片 ======
class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record});
  final FeedbackRecord record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Thumb(imageUrl: record.imageUrl),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(record.summary ?? '這次練習很棒！', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star, size: 16, color: Colors.amber.shade700),
                          const SizedBox(width: 4),
                          Text('${record.score ?? 0} / 100', style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if ((record.highlight ?? '').isNotEmpty)
              _KVRow(icon: Icons.check_circle, label: '亮點', text: record.highlight!),
            if ((record.suggestion ?? '').isNotEmpty)
              _KVRow(icon: Icons.lightbulb, label: '建議', text: record.suggestion!),
            if ((record.tip ?? '').isNotEmpty)
              _KVRow(icon: Icons.tips_and_updates, label: '小提示', text: record.tip!),
            if ((record.challenge ?? '').isNotEmpty)
              _KVRow(icon: Icons.flag, label: '挑戰', text: record.challenge!),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: record.techniques.map((t) => Chip(label: Text(t))).toList(),
            ),
            const SizedBox(height: 8),
            _SkillMiniBars(skill: record.skill),
          ],
        ),
      ),
    );
  }
}

class _KVRow extends StatelessWidget {
  const _KVRow({required this.icon, required this.label, required this.text});
  final IconData icon;
  final String label;
  final String text;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text('$label：', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({this.imageUrl});
  final String? imageUrl;
  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surfaceVariant,
      ),
      child: const Icon(Icons.photo, size: 28),
    );
    if (imageUrl == null || imageUrl!.isEmpty) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(imageUrl!, width: 72, height: 72, fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder),
    );
  }
}

class _SkillMiniBars extends StatelessWidget {
  const _SkillMiniBars({required this.skill});
  final SkillSnapshot skill;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _mini('構圖', skill.composition),
        _mini('光線', skill.lighting),
        _mini('色彩', skill.color),
        _mini('主體', skill.subject),
      ],
    );
  }

  Widget _mini(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        children: [
          SizedBox(width: 40, child: Text(label)),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (value.clamp(0, 100)) / 100,
                minHeight: 8,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(width: 28, child: Text(value.toString(), textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}

/// ====== 狀態組件 ======
class _LoadingState extends StatelessWidget {
  const _LoadingState();
  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.camera_alt_outlined, size: 48),
            SizedBox(height: 8),
            Text('還沒有學習紀錄，拍一張開始你的攝影旅程吧！'),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 8),
            Text('發生錯誤'),
            const SizedBox(height: 4),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
