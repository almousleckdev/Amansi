import 'package:flutter/material.dart';
import '../features/home/presentation/screens/home_screen.dart';

class CustomerApp extends StatelessWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amansi Customer',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
