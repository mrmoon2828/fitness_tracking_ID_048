class Workout {
  String id;
  String name;
  int duration; // Duration in minutes
  String notes;
  final DateTime date;

  Workout({
    required this.id,
    required this.name,
    required this.duration,
    required this.notes,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'duration': duration,
    'notes': notes,
    'date': date.toIso8601String().split('T')[0],  // YYYY-MM-DD format
  };

  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
    id: json['id'],
    name: json['name'],
    duration: json['duration'] is int ? json['duration'] : int.parse(json['duration'].toString()),
    notes: json['notes'],
    date: DateTime.parse(json['date']),
  );
}
