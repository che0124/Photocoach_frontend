class UserPref {
  final String? goal;
  final String? genre;
  final String tone;

  UserPref({
    this.goal,
    this.genre,
    this.tone = 'supportive',
  });

  Map<String, dynamic> toJson() => {
        'goal': goal,
        'genre': genre,
        'tone': tone,
      };
}
