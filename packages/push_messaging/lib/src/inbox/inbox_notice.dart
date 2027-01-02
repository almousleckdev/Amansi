import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class InboxNotice {
  const InboxNotice({required this.icon, required this.color, required this.title, required this.body});

  final AmansiIconData icon;
  final Color color;
  final String title;
  final String body;
}
