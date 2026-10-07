import 'package:flutter/material.dart';
import '../adaptive/amansi_app_bar.dart';

class AmansiScaffold extends StatelessWidget {
  const AmansiScaffold({
    super.key,
    this.title,
    required this.body,
    this.bottomNavigationBar,
  });

  final String? title;
  final Widget body;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title != null ? AmansiAppBar(title: title) : null,
      body: body,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
