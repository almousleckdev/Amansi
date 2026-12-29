import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class VendorTabPage extends StatelessWidget {
  const VendorTabPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AmansiAppBar(title: title));
  }
}
