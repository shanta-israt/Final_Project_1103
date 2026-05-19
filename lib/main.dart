import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';
import 'home_page.dart';

void main() async {
  // Required before any Flutter or async setup
  WidgetsFlutterBinding.ensureInitialized();

  // Connect the app to your Supabase project
  await Supabase.initialize(
    url: 'https://ccayiyypcgyjewzqpibd.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNjYXlpeXlwY2d5amV3enFwaWJkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkwMDk1NTYsImV4cCI6MjA5NDU4NTU1Nn0.uPsth-UufAy2NUzcavvM2yswlvIQBADZqOlJWCxb06Y',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Check if a user is already logged in when app opens
    final session = Supabase.instance.client.auth.currentSession;

    return MaterialApp(
      title: 'TrainGo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      // If already logged in → go to Home, otherwise → go to Login
      home: session != null ? const HomePage() : const LoginPage(),
    );
  }
}