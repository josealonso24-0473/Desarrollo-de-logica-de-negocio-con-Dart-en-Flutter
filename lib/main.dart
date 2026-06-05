import 'package:flutter/material.dart';
import 'screens/splash_screen.dart'; // ← cambiar este import

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión de Tareas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1565C0),
        useMaterial3: true,
      ),
      home: const SplashScreen(), // ← cambiar HomeScreen por SplashScreen
    );
  }
}