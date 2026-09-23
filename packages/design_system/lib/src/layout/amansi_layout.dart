import 'package:flutter/material.dart';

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
      appBar: title != null ? AppBar(title: Text(title!)) : null,
      body: body,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
