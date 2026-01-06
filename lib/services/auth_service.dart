import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  AuthService();

  Future<bool> register(String email, String password) async {
    final res = await _client.auth.signUp(email: email, password: password);
    return res.user != null;
  }

  Future<bool> login(String email, String password) async {
    final res = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return res.user != null;
  }

  Future<void> logout() async {
    await _client.auth.signOut();
  }

  bool isLoggedIn() {
    return _client.auth.currentUser != null;
  }

  String? getCurrentUserId() {
    return _client.auth.currentUser?.id;
  }

  String? getCurrentUserEmail() {
    return _client.auth.currentUser?.email;
  }
}
