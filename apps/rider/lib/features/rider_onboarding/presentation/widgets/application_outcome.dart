import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ApplicationOutcome {
  const ApplicationOutcome({required this.icon, required this.color, required this.title, required this.message});

  factory ApplicationOutcome.of(AppLocalizations l10n, {required String? status, required String? reason}) {
    String restricted(String intro) => reason == null ? l10n.onbContactSupport : intro;
    return switch (status) {
      'APPROVED' => ApplicationOutcome(
        icon: AmansiIcons.check,
        color: AmansiColors.success,
        title: l10n.onbApprovedTitle,
        message: l10n.onbApprovedMessage,
      ),
      'REJECTED' => ApplicationOutcome(
        icon: AmansiIcons.close,
        color: AmansiColors.danger,
        title: l10n.onbRejectedTitle,
        message: restricted(l10n.onbRejectedIntro),
      ),
      'SUSPENDED' => ApplicationOutcome(
        icon: AmansiIcons.pause,
        color: AmansiColors.danger,
        title: l10n.onbSuspendedTitle,
        message: restricted(l10n.onbSuspendedIntro),
      ),
      'DEACTIVATED' => ApplicationOutcome(
        icon: AmansiIcons.blocked,
        color: AmansiColors.danger,
        title: l10n.onbDeactivatedTitle,
        message: restricted(l10n.onbDeactivatedIntro),
      ),
      _ => ApplicationOutcome(
        icon: AmansiIcons.waiting,
        color: AmansiColors.primary,
        title: l10n.onbWaitingTitle,
        message: l10n.onbWaitingMessage,
      ),
    };
  }

  final AmansiIconData icon;
  final Color color;
  final String title;
  final String message;
}
