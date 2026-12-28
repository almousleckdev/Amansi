import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_api_exception.dart';
import '../models/call_problem.dart';
import '../state/call_availability_controller.dart';
import '../state/call_controller.dart';
import '../state/call_settings_provider.dart';
import '../strings/call_strings.dart';
import 'call_problem_notice.dart';

class OrderCall {
  const OrderCall._();

  static final _completeNumber = RegExp(r'^\+[1-9]\d{7,14}$');
  static const _availabilityWait = Duration(seconds: 4);
  static const _solvedByPhone = {CallProblem.notSupported, CallProblem.unavailable, CallProblem.network};

  static Future<void> start(
    BuildContext context, {
    required String? orderId,
    required ChatRole counterpart,
    required String name,
    required String? phoneNumber,
    required Future<void> Function(String phoneNumber) dial,
    String? avatarUrl,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final number = phoneNumber != null && _completeNumber.hasMatch(phoneNumber) ? phoneNumber : null;
    final inApp = orderId != null && await _isAvailable(container);
    if (!context.mounted) return;
    final problem = inApp
        ? await container
              .read(callProvider.notifier)
              .startIn(() => _conversationOf(container, orderId, counterpart), name: name, avatarUrl: avatarUrl)
        : CallProblem.unavailable;
    if (problem == null || !context.mounted) return;
    if (number == null || !_solvedByPhone.contains(problem)) {
      final openedSettings = await showCallProblem(
        context,
        problem,
        openSettings: container.read(callSettingsProvider),
      );
      if (number == null || openedSettings || problem != CallProblem.microphoneRefused || !context.mounted) return;
    }
    final strings = CallStrings.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: strings.phoneCallTitle,
      content: strings.phoneCallMessage,
      confirmText: strings.phoneCallConfirm,
      cancelText: strings.notNow,
    );
    if (confirmed && context.mounted) await dial(number);
  }

  static Future<bool> _isAvailable(ProviderContainer container) async {
    if (container.read(callAvailabilityProvider)?.available ?? false) return true;
    final fresh = await container
        .read(callAvailabilityProvider.notifier)
        .refresh()
        .timeout(_availabilityWait, onTimeout: () => null);
    return fresh?.available ?? false;
  }

  static Future<String> _conversationOf(ProviderContainer container, String orderId, ChatRole counterpart) async {
    try {
      final chat = container.read(chatApiProvider);
      return (await chat.openOrderChat(orderId: orderId, counterpart: counterpart)).id;
    } on ChatApiException catch (failure) {
      throw CallApiException(status: failure.status, code: failure.code);
    }
  }
}
