import '../../../l10n/generated/app_localizations.dart';

class InvitationTimeLeft {
  const InvitationTimeLeft._();

  static String of(AppLocalizations l10n, Duration left) {
    if (left <= Duration.zero) return l10n.inviteExpired;
    if (left.inDays >= 1) return l10n.inviteTimeDays(left.inDays, left.inHours % 24);
    if (left.inHours >= 1) return l10n.inviteTimeHours(left.inHours, left.inMinutes % 60);
    return l10n.inviteTimeMinutes(left.inMinutes < 1 ? 1 : left.inMinutes);
  }
}
