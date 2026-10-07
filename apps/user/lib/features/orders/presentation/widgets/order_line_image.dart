import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class OrderLineImage extends StatelessWidget {
  const OrderLineImage({super.key, required this.url, this.size = 44});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AmansiImageTile(url: url, size: size, placeholder: AmansiIcons.restaurant, borderRadius: 10);
  }
}
