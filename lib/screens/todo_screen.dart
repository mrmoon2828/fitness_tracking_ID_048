import 'package:flutter/material.dart';
 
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
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    _storageService = StorageService();
    await _loadTodos();
  }

  Future<void> _loadTodos() async {
    setState(() => _isLoading = true);
    try {
      final todos = await _storageService.getTodos(widget.date);
      setState(() {
        _todos = todos;
      });
    } catch (e) {
      print('Error loading todos: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading todos: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addTodo() async {
    final task = _taskController.text.trim();
    if (task.isEmpty) return;

    final todo = Todo(id: const Uuid().v4(), task: task, date: widget.date);
    
    // Add to local list immediately
    setState(() {
      _todos.add(todo);
    });
    _taskController.clear();

    // Save individual todo to Supabase
    try {
      await _storageService.saveTodo(todo);
      // Reload to confirm save
      await _loadTodos();
    } catch (e) {
      print('Error adding todo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding todo: $e')),
        );
      }
    }
  }

  Future<void> _toggleTodo(Todo todo) async {
    // Update local state immediately
    todo.isCompleted = !todo.isCompleted;
    setState(() {});

    // Save individual todo to Supabase
    try {
      await _storageService.saveTodo(todo);
      // Reload to confirm save
      await _loadTodos();
    } catch (e) {
      print('Error updating todo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating todo: $e')),
        );
      }
    }
  }

  Future<void> _deleteTodo(Todo todo) async {
    // Remove from local list immediately
    _todos.remove(todo);
    setState(() {});

    // Delete from Supabase
    try {
      await _storageService.deleteTodo(todo.id);
      // Reload to confirm deletion
      await _loadTodos();
    } catch (e) {
      print('Error deleting todo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting todo: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('To-Do List')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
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
                    child: _todos.isEmpty
                        ? const Center(
                            child: Text('No todos yet. Add one to get started!'),
                          )
                        : ListView.builder(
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
