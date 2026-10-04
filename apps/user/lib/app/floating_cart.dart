import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/cart/presentation/providers/cart_provider.dart';
import '../features/restaurant/presentation/screens/restaurant_screen.dart';
import '../l10n/generated/app_localizations.dart';

class FloatingCart extends ConsumerWidget {
  const FloatingCart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider).valueOrNull;
    final locationId = cart?.location?.id;
    if (cart == null || cart.isEmpty || locationId == null) return const SizedBox.shrink();
    return AmansiFloatingCartButton(
      count: cart.itemCount,
      tooltip: AppLocalizations.of(context).viewCartAction,
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => RestaurantScreen(locationId: locationId)),
      ),
    );
  }
}
