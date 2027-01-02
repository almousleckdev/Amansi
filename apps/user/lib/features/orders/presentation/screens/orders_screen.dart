import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../../user_auth/presentation/widgets/sign_in_prompt.dart';
import '../widgets/order_history_list.dart';
import '../widgets/order_refunds_list.dart';
import '../widgets/to_review_list.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key, this.initialTab = allTab});

  static const allTab = 0;
  static const toReviewTab = 1;

  final int initialTab;

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!ref.watch(isSignedInProvider)) {
      return Scaffold(
        backgroundColor: AmansiColors.surface,
        appBar: AmansiAppBar(title: l10n.ordersTabLabel),
        body: SignInPrompt(icon: AmansiIcons.orders, title: l10n.guestOrdersTitle, message: l10n.guestOrdersMessage),
      );
    }
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.ordersTabLabel),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            child: AmansiTabBar(
              labels: [l10n.ordersTabAll, l10n.ordersTabToReview, l10n.ordersTabRefunds],
              selectedIndex: _tab,
              onChanged: (index) => setState(() => _tab = index),
            ),
          ),
          Expanded(
            child: switch (_tab) {
              OrdersScreen.allTab => const OrderHistoryList(),
              OrdersScreen.toReviewTab => const ToReviewList(),
              _ => const OrderRefundsList(),
            },
          ),
        ],
      ),
    );
  }
}
