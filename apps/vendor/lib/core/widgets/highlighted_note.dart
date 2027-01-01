import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class HighlightedNote extends StatelessWidget {
  const HighlightedNote({super.key, required this.note});

  final String note;

  @override
  Widget build(BuildContext context) => AmansiNote(
    message: note,
    margin: const EdgeInsets.only(top: AmansiSpacing.s),
  );
}
