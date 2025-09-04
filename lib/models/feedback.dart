class SkillSnapshot {
  final int composition;
  final int lighting;
  final int color;
  final int subject;

  const SkillSnapshot({
    required this.composition,
    required this.lighting,
    required this.color,
    required this.subject,
  });

  factory SkillSnapshot.fromJson(Map<String, dynamic>? j) {
    if (j == null) {
      return const SkillSnapshot(
        composition: 0,
        lighting: 0,
        color: 0,
        subject: 0,
      );
    }
    return SkillSnapshot(
      composition: (j['composition'] ?? 0) as int,
      lighting: (j['lighting'] ?? 0) as int,
      color: (j['color'] ?? 0) as int,
      subject: (j['subject'] ?? 0) as int,
    );
  }
}

class FeedbackRecord {
  final int id;
  final int photoId;
  final String? imageUrl; // 方便列表顯示縮圖（若後端有回）
  final int? score; // 0~100
  final String? summary; // 一句話總結
  final String? highlight;
  final String? suggestion;
  final String? tip;
  final String? challenge;
  final List<String> techniques; // 標籤
  final DateTime createdAt;
  final SkillSnapshot skill;

  FeedbackRecord({
    required this.id,
    required this.photoId,
    required this.createdAt,
    required this.techniques,
    required this.skill,
    this.imageUrl,
    this.score,
    this.summary,
    this.highlight,
    this.suggestion,
    this.tip,
    this.challenge,
  });

  factory FeedbackRecord.fromJson(Map<String, dynamic> j) {
    return FeedbackRecord(
      id: j['id'] as int,
      photoId: j['photo_id'] as int,
      imageUrl: j['image_url'] as String?,
      score: j['score'] as int?,
      summary: j['summary'] as String?,
      highlight: j['highlight'] as String?,
      suggestion: j['suggestion'] as String?,
      tip: j['tip'] as String?,
      challenge: j['challenge'] as String?,
      techniques:
          (j['techniques'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      createdAt: DateTime.parse(j['created_at'] as String),
      skill: SkillSnapshot.fromJson(
        j['skill_snapshot'] as Map<String, dynamic>?,
      ),
    );
  }
}
