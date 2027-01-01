import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../providers/can_receive_gift_provider.dart';
import '../providers/gift_of_the_day_controller.dart';
import 'received_coupon.dart';

class GiftOfTheDay extends ConsumerStatefulWidget {
  const GiftOfTheDay({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<GiftOfTheDay> createState() => _GiftOfTheDayState();
}

class _GiftOfTheDayState extends ConsumerState<GiftOfTheDay> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(canReceiveGiftProvider, (_, _) => unawaited(_ask()), fireImmediately: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_ask());
  }

  bool get _homeIsShown => mounted && ref.read(canReceiveGiftProvider) && (ModalRoute.of(context)?.isCurrent ?? true);

  Future<void> _ask() async {
    await Future<void>.value();
    if (!_homeIsShown) return;
    final coupon = await ref.read(giftOfTheDayProvider.notifier).ask();
    if (coupon == null || !mounted || !_homeIsShown) return;
    await showAmansiBadgeDialog(
      context: context,
      icon: AmansiIcons.gift,
      closeLabel: AppLocalizations.of(context).closeAction,
      builder: (dialogContext) => ReceivedCoupon(coupon: coupon, onChooseMeal: () => Navigator.of(dialogContext).pop()),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
