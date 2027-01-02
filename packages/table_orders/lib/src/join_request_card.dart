import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/table_order_strings.dart';
import 'waiting_person.dart';

class JoinRequestCard extends StatefulWidget {
  const JoinRequestCard({super.key, required this.person, required this.onAnswer, this.note});

  final WaitingPerson person;
  final String? note;
  final Future<void> Function({required bool accept}) onAnswer;

  @override
  State<JoinRequestCard> createState() => _JoinRequestCardState();
}

class _JoinRequestCardState extends State<JoinRequestCard> {
  bool _answering = false;

  Future<void> _answer({required bool accept}) async {
    setState(() => _answering = true);
    try {
      await widget.onAnswer(accept: accept);
    } finally {
      if (mounted) setState(() => _answering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = TableOrderStrings.of(context);
    return AmansiSectionCard(
      title: strings.wantsToJoin(widget.person.name ?? strings.guest),
      subtitle: widget.note,
      child: Row(
        children: [
          Expanded(
            child: AmansiButton(
              label: strings.refuse,
              secondary: true,
              onPressed: _answering ? null : () => _answer(accept: false),
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Expanded(
            child: AmansiButton(label: strings.accept, onPressed: _answering ? null : () => _answer(accept: true)),
          ),
        ],
      ),
    );
  }
}
