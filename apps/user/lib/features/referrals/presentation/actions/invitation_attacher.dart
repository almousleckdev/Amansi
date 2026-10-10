import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/invitation_token_parser.dart';
import '../providers/invitation_overview_controller.dart';
import '../providers/referred_by_provider.dart';
import 'attach_outcome.dart';

Future<AttachOutcome> attachInvitation(BuildContext context, WidgetRef ref, String scanned) async {
  final l10n = AppLocalizations.of(context);
  final token = InvitationTokenParser.parse(scanned);
  if (token == null) return AttachOutcome.refused(l10n.attachInvalidCode);
  try {
    final result = await ref.read(referralRepositoryProvider).attach(token);
    ref.invalidate(referredByProvider);
    ref.invalidate(invitationOverviewProvider);
    return AttachOutcome.joined(result);
  } on ApiException catch (error) {
    if (!context.mounted) return AttachOutcome.refused(l10n.errorGeneric);
    return AttachOutcome.refused(localizeApiError(context, error));
  }
}
