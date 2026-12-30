import 'package:flutter/widgets.dart';

class AmansiMenuSection {
  const AmansiMenuSection({required this.id, required this.title, required this.tiles, this.count = 0});

  final String id;
  final String title;
  final List<Widget> tiles;
  final int count;
}
