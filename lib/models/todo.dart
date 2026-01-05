class Todo {
  final String id;
  final String task;
  bool isCompleted;
  final DateTime date;

  Todo({
    required this.id,
    required this.task,
    this.isCompleted = false,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'task': task,
    'isCompleted': isCompleted,
    'date': date.toIso8601String(),
  };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    id: json['id'],
    task: json['task'],
    isCompleted: json['isCompleted'] ?? false,
    date: DateTime.parse(json['date']),
  );
}
