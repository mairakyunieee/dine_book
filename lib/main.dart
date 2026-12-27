import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const DineBookApp());
}

class DineBookApp extends StatelessWidget {
  const DineBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DineBook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
