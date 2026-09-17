import 'package:flutter/material.dart';
import '../features/home/presentation/screens/home_screen.dart';

class DriverApp extends StatelessWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amansi Driver',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
