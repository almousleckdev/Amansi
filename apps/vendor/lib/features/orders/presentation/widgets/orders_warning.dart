import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class OrdersWarning extends StatelessWidget {
  const OrdersWarning({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      color: AmansiColors.messageError,
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AmansiColors.surface),
      ),
    ),
  );
}
