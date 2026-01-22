class Mood {
  String mood; // e.g., "Happy", "Sad", etc.
  final DateTime date;

  Mood({required this.mood, required this.date});

  Map<String, dynamic> toJson() => {
    'mood': mood,
    'date': date.toIso8601String().split('T')[0],  // YYYY-MM-DD format
  };

  factory Mood.fromJson(Map<String, dynamic> json) =>
      Mood(mood: json['mood'], date: DateTime.parse(json['date']));
}
