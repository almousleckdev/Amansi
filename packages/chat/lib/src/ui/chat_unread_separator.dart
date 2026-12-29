import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'chat_labelled_rule.dart';

class ChatUnreadSeparator extends StatelessWidget {
  const ChatUnreadSeparator({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) =>
      ChatLabelledRule(label: label, textColor: AmansiColors.danger, lineColor: AmansiColors.danger);
}
