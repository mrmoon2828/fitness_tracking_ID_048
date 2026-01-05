class StepData {
  int steps;
  int goal;
  final DateTime date;

  StepData({required this.steps, required this.goal, required this.date});

  Map<String, dynamic> toJson() => {
    'steps': steps,
    'goal': goal,
    'date': date.toIso8601String(),
  };

  factory StepData.fromJson(Map<String, dynamic> json) => StepData(
    steps: json['steps'],
    goal: json['goal'],
    date: DateTime.parse(json['date']),
  );
}
