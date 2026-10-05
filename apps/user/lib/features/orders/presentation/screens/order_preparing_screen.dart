import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/presentation/providers/nearby_storefront_list_provider.dart';
import '../../../home/presentation/widgets/storefront_restaurant_card.dart';
import '../../data/order_dto.dart';
import '../widgets/order_details_dialog.dart';

class OrderPreparingScreen extends ConsumerWidget {
  const OrderPreparingScreen({super.key, required this.order});

  static const _suggestionCount = 6;

  final OrderDto order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final suggestions = ref.watch(nearbyStorefrontListProvider).valueOrNull ?? const [];
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.xs, AmansiSpacing.m, AmansiSpacing.l),
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AmansiTextButton(
                label: l10n.paymentDoneAction,
                color: AmansiColors.textMuted,
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              ),
            ),
            const SizedBox(height: AmansiSpacing.l),
            Text(
              l10n.orderPreparingTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.25),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Center(
              child: SizedBox(
                width: 260,
                child: AmansiButton(
                  label: l10n.orderViewDetailsAction,
                  pill: true,
                  secondary: true,
                  foregroundColor: AmansiColors.textMuted,
                  onPressed: () => showOrderDetailsDialog(context, order),
                ),
              ),
            ),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: AmansiSpacing.xl),
              _SectionTitle(text: l10n.orderPreparingMoreRestaurants),
              const SizedBox(height: AmansiSpacing.m),
              for (final location in suggestions.take(_suggestionCount))
                Padding(
                  padding: const EdgeInsets.only(bottom: AmansiSpacing.m - 4),
                  child: StorefrontRestaurantCard(location: location),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: AmansiDivider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
          child: Text(text, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 16)),
        ),
        const Expanded(child: AmansiDivider()),
      ],
    );
  }
}
