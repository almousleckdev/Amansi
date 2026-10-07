import 'package:flutter/widgets.dart';
import '../adaptive/amansi_list_tile.dart';
import 'amansi_progress_step.dart';

class AmansiProgressTracker extends StatelessWidget {
  const AmansiProgressTracker({super.key, required this.steps});

  final List<AmansiProgressStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: steps.map((step) => AmansiListTile(
        title: Text(step.title),
        subtitle: step.subtitle != null ? Text(step.subtitle!) : Text(step.state.name),
        onTap: step.onTap,
      )).toList(),
    );
  }
}
