import 'package:flutter/widgets.dart';
import 'amansi_progress_step_state.dart';

class AmansiProgressStep {
  const AmansiProgressStep({
    required this.title,
    this.subtitle,
    required this.state,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final AmansiProgressStepState state;
  final VoidCallback? onTap;
}
