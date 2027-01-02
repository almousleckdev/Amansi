import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/widgets/chosen_dishes_section.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import '../../application/table_basket.dart';
import '../../application/table_place.dart';
import '../../data/table_order_request.dart';
import '../../data/table_visit.dart';
import '../people_words.dart';
import '../providers/open_table_visits_provider.dart';
import '../providers/table_basket_provider.dart';
import '../providers/table_menu_provider.dart';
import '../providers/table_visit_provider.dart';
import '../table_error_message.dart';
import '../table_payment_screen.dart';
import '../widgets/table_payment_choice.dart';
import 'table_visit_screen.dart';

class TableOrderScreen extends ConsumerStatefulWidget {
  const TableOrderScreen({super.key, required this.place});

  final TablePlace place;

  @override
  ConsumerState<TableOrderScreen> createState() => _TableOrderScreenState();
}

class _TableOrderScreenState extends ConsumerState<TableOrderScreen> {
  TablePayment _payment = TablePayment.app;
  bool _sending = false;

  late final _basket = tableBasketProvider(widget.place.basketKey);

  Future<TableVisit> _place(TableOrderRequest order) {
    final visits = ref.read(tableVisitRepositoryProvider);
    return switch (widget.place) {
      TablePlace(:final visitId?) => visits.addOrder(visitId, order),
      TablePlace(:final code, :final people) => visits.start(tableCode: code!, partySize: people, order: order),
    };
  }

  Future<void> _send() async {
    if (!await requireSignIn(context, ref) || !mounted) return;
    final TableBasket(:dishes, :requestId) = ref.read(_basket);
    setState(() => _sending = true);
    try {
      final visit = await _place(
        TableOrderRequest(payment: _payment, dishes: dishes.lines, total: dishes.total!, requestId: requestId),
      );
      if (!mounted) return;
      _open(visit);
    } on ApiException catch (failure) {
      if (!mounted) return;
      _explain(failure);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _open(TableVisit visit) {
    final navigator = Navigator.of(context);
    final basket = ref.read(_basket.notifier);
    ref.invalidate(openTableVisitsProvider);
    ref.invalidate(tableVisitProvider(visit.id));
    unawaited(
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => TableVisitScreen(visitId: visit.id)),
        (route) => route.isFirst,
      ),
    );
    if (visit.toPay case final order? when _payment == TablePayment.app) {
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => tablePaymentScreen(visit.id, order))));
    }
    basket.clear();
  }

  void _explain(ApiException failure) {
    showAmansiMessage(context, tableErrorMessage(context, failure), tone: AmansiMessageTone.error);
    if (failure.code == 'REQUEST_ALREADY_USED') ref.read(_basket.notifier).renewRequest();
    if (failure.code == 'TOTAL_CHANGED') {
      ref.read(_basket.notifier).clear();
      ref.invalidate(tableMenuProvider(widget.place.locationId));
      Navigator.of(context).pop();
    }
  }

  void _remove(int index) {
    ref.read(_basket.notifier).removeAt(index);
    if (ref.read(_basket).dishes.isEmpty) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final place = widget.place;
    final dishes = ref.watch(_basket).dishes;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.tableMyOrderTitle),
      bottomNavigationBar: BottomActionBar(
        loading: _sending,
        actionLabel: _payment == TablePayment.app ? l10n.tableOrderAndPay : l10n.tableSendToKitchen,
        onPressed: dishes.isEmpty || _sending ? null : _send,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          TablePlaceCard(
            number: place.tableNumber,
            title: l10n.tableNumber(place.tableNumber),
            detail: '${place.restaurantName}, ${peopleWords(l10n, place.people)}',
          ),
          const SizedBox(height: AmansiSpacing.m),
          ChosenDishesSection(
            title: l10n.tableMyDishes,
            totalLabel: l10n.checkoutTotalLabel,
            dishes: dishes,
            onAdd: () => Navigator.of(context).pop(),
            onRemove: _remove,
          ),
          const SizedBox(height: AmansiSpacing.l),
          Text(l10n.tableHowToPay, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          for (final payment in TablePayment.values) ...[
            const SizedBox(height: AmansiSpacing.s),
            TablePaymentChoice(
              payment: payment,
              title: payment == TablePayment.app ? l10n.tablePayNowTitle : l10n.tablePayCashTitle,
              note: payment == TablePayment.app ? l10n.tablePayNowNote : l10n.tablePayCashNote,
              selected: payment == _payment,
              onSelect: _sending ? null : () => setState(() => _payment = payment),
            ),
          ],
        ],
      ),
    );
  }
}
