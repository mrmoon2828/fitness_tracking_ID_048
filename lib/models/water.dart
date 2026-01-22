class WaterIntake {
  int glasses; // number of glasses
  int goal; // daily goal
  final DateTime date;

  WaterIntake({required this.glasses, required this.goal, required this.date});

  Map<String, dynamic> toJson() => {
    'glasses': glasses,
    'goal': goal,
    'date': date.toIso8601String().split('T')[0],  // YYYY-MM-DD format
  };

  factory WaterIntake.fromJson(Map<String, dynamic> json) => WaterIntake(
    glasses: json['glasses'],
    goal: json['goal'],
    date: DateTime.parse(json['date']),
  );
}
