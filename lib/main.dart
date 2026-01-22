
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard_screen.dart';

// Supabase credentials (provided)
const _supabaseUrl = 'https://sqmtgxhahwrwbtvnzpxb.supabase.co';
const _supabaseAnonKey = 'sb_publishable_44UZrUxvkDl6Fb9mcMKnAA_W0VTzNPI';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: _supabaseUrl,
    anonKey: _supabaseAnonKey,
    authCallbackUrlHostname: 'login-callback',
  );

  final currentUser = Supabase.instance.client.auth.currentUser;
  final isLoggedIn = currentUser != null;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, this.isLoggedIn = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness Tracking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: isLoggedIn ? const DashboardScreen() : const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),// final
      },
    );
  }
}
