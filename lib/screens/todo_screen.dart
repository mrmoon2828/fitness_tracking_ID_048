import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../services/storage_service.dart';
import '../models/todo.dart';

class TodoScreen extends StatefulWidget {
  final DateTime date;

  const TodoScreen({super.key, required this.date});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  late StorageService _storageService;
  List<Todo> _todos = [];
  final _taskController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    final prefs = await SharedPreferences.getInstance();
    _storageService = StorageService(prefs);
    await _loadTodos();
  }

  Future<void> _loadTodos() async {
    final todos = await _storageService.getTodos(widget.date);
    setState(() {
      _todos = todos;
    });
  }

  Future<void> _addTodo() async {
    final task = _taskController.text.trim();
    if (task.isEmpty) return;

    final todo = Todo(id: const Uuid().v4(), task: task, date: widget.date);
    _todos.add(todo);
    await _storageService.saveTodos(widget.date, _todos);
    _taskController.clear();
    setState(() {});
  }

  Future<void> _toggleTodo(Todo todo) async {
    todo.isCompleted = !todo.isCompleted;
    await _storageService.saveTodos(widget.date, _todos);
    setState(() {});
  }

  Future<void> _deleteTodo(Todo todo) async {
    _todos.remove(todo);
    await _storageService.saveTodos(widget.date, _todos);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('To-Do List')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Add todo form
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: const InputDecoration(labelText: 'New Task'),
                  ),
                ),
                IconButton(icon: const Icon(Icons.add), onPressed: _addTodo),
              ],
            ),
            const SizedBox(height: 20),
            // List of todos
            Expanded(
              child: ListView.builder(
                itemCount: _todos.length,
                itemBuilder: (context, index) {
                  final todo = _todos[index];
                  return Card(
                    child: ListTile(
                      title: Text(
                        todo.task,
                        style: TextStyle(
                          decoration: todo.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      leading: Checkbox(
                        value: todo.isCompleted,
                        onChanged: (_) => _toggleTodo(todo),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteTodo(todo),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
