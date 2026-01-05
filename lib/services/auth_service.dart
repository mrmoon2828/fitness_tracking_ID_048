import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  final SharedPreferences prefs;
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'currentUser';

  AuthService(this.prefs);

  Future<bool> register(String username, String password) async {
    final users = await _getUsers();
    if (users.any((u) => u.username == username)) {
      return false; // User already exists
    }
    users.add(User(username: username, password: password));
    await _saveUsers(users);
    return true;
  }

  Future<bool> login(String username, String password) async {
    final users = await _getUsers();
    final user = users.firstWhere(
      (u) => u.username == username && u.password == password,
      orElse: () => User(username: '', password: ''),
    );
    if (user.username.isNotEmpty) {
      await prefs.setString(_currentUserKey, username);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    await prefs.remove(_currentUserKey);
  }

  Future<bool> isLoggedIn() async {
    final currentUser = prefs.getString(_currentUserKey);
    return currentUser != null;
  }

  Future<String?> getCurrentUser() async {
    return prefs.getString(_currentUserKey);
  }

  Future<List<User>> _getUsers() async {
    final usersJson = prefs.getStringList(_usersKey) ?? [];
    return usersJson.map((json) => User.fromJson(jsonDecode(json))).toList();
  }

  Future<void> _saveUsers(List<User> users) async {
    final usersJson = users.map((u) => jsonEncode(u.toJson())).toList();
    await prefs.setStringList(_usersKey, usersJson);
  }
}
