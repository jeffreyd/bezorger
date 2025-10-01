import 'package:flutter/material.dart';
import 'screens/package_list_screen.dart';

void main() {
  runApp(const BezorgerApp());
}

class BezorgerApp extends StatelessWidget {
  const BezorgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bezorger',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        useMaterial3: true,
      ),
      home: const PackageListScreen(),
    );
  }
}
