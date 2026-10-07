import 'package:flutter/material.dart';

class OrderDetailsHeading extends StatelessWidget {
  const OrderDetailsHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600));
}
