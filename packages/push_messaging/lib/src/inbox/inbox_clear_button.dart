import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'inbox_provider.dart';
import 'strings/inbox_strings.dart';

class InboxClearButton<T> extends ConsumerWidget {
  const InboxClearButton({
    super.key,
    required this.inbox,
    required this.describeError,
    this.color = AmansiColors.primary,
    this.sharedByTeam = false,
  });

  final InboxProvider<T> inbox;
  final String Function(BuildContext context, ApiException failure) describeError;
  final Color color;
  final bool sharedByTeam;

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final strings = InboxStrings.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: strings.clearTitle,
      content: sharedByTeam ? strings.clearForTeamMessage : strings.clearMessage,
      confirmText: strings.clearAll,
      cancelText: strings.cancel,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(inbox.notifier).clear();
    } on ApiException catch (failure) {
      if (!context.mounted) return;
      showAmansiMessage(context, describeError(context, failure), tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(inbox).valueOrNull?.items.isEmpty ?? true) return const SizedBox.shrink();
    return AmansiIconButton(
      icon: AmansiIcons.delete,
      color: color,
      tooltip: InboxStrings.of(context).clearAll,
      onPressed: () => _clear(context, ref),
    );
  }
}
