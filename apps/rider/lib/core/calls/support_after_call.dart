import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import 'support_requests_provider.dart';

class SupportAfterCall extends ConsumerWidget {
  const SupportAfterCall({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(supportRequestsProvider, (_, _) => _open(context, ref));
    return child;
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final failure = await ChatNavigation.openSupport(context, ref);
    if (failure != null && context.mounted) {
      showAmansiMessage(context, AppLocalizations.of(context).chatUnavailableMessage, tone: AmansiMessageTone.error);
    }
  }
}
