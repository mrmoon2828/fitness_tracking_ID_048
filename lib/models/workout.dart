class Workout {
  String id;
  String name;
  String duration;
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
    'date': date.toIso8601String(),
  };

  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
    id: json['id'],
    name: json['name'],
    duration: json['duration'],
    notes: json['notes'],
    date: DateTime.parse(json['date']),
  );
}
