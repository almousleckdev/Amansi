import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../messages/presentation/open_order_chat.dart';

class MessageCustomerButton extends ConsumerWidget {
  const MessageCustomerButton({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AmansiContactButton(
    icon: AmansiIcons.chat,
    label: AppLocalizations.of(context).messageCustomerAction,
    unreadCount: ref.watch(orderChatUnreadProvider((orderId: orderId, counterpart: ChatRole.customer))),
    onPressed: () => openOrderChat(context, ref, orderId: orderId, counterpart: ChatRole.customer),
  );
}
