import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/tracking_driver_dto.dart';
import 'call_action.dart';
import 'rider_contact.dart';

Future<void> contactRider(
  BuildContext context,
  WidgetRef ref, {
  required String orderId,
  required TrackingDriverDto driver,
}) async {
  final l10n = AppLocalizations.of(context);
  final choice = await showAmansiChoiceSheet<RiderContact>(
    context: context,
    title: l10n.trackingChatRider,
    cancelLabel: l10n.cancelAction,
    choices: [
      AmansiChoice(value: RiderContact.chat, label: l10n.trackingChatInApp),
      AmansiChoice(value: RiderContact.call, label: l10n.trackingCallRider),
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case RiderContact.chat:
      final failure = await ChatNavigation.openOrderChat(context, ref, orderId: orderId, counterpart: ChatRole.rider);
      if (failure != null && context.mounted) {
        showAmansiMessage(context, l10n.chatUnavailableMessage, tone: AmansiMessageTone.error);
      }
    case RiderContact.call:
      await OrderCall.start(
        context,
        orderId: orderId,
        counterpart: ChatRole.rider,
        name: driver.name,
        avatarUrl: driver.photoUrl,
        phoneNumber: driver.phoneNumber,
        dial: (phoneNumber) => callPhone(context, ref, phoneNumber),
      );
  }
}
