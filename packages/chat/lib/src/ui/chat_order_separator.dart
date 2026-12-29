import 'package:flutter/widgets.dart';

import 'chat_labelled_rule.dart';

class ChatOrderSeparator extends StatelessWidget {
  const ChatOrderSeparator({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => ChatLabelledRule(label: label);
}
