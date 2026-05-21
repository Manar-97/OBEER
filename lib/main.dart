import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://mjczuwmmxplotjuwbhzp.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1qY3p1d21teHBsb3RqdXdiaHpwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkzODYwMDUsImV4cCI6MjA5NDk2MjAwNX0.OpyR1KVLkz6uOqGwHLNVyMgdYM9qiXXVPuN3wNcA-Bg',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'OBEER',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: Scaffold(body: Center(child: Text('OBEER'))),
    );
  }
}
