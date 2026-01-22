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
    'is_completed': isCompleted,  // Use snake_case for database column
    'date': date.toIso8601String().split('T')[0],  // YYYY-MM-DD format
  };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    id: json['id'],
    task: json['task'],
    isCompleted: json['is_completed'] ?? false,  // Use snake_case for database column
    date: DateTime.parse(json['date']),
  );
}
