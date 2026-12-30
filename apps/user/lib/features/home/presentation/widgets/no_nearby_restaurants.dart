import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_links_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import 'no_restaurant_painter.dart';

class NoNearbyRestaurants extends ConsumerWidget {
  const NoNearbyRestaurants({super.key});

  static const _buttonWidth = 240.0;

  Future<void> _changeAddress(BuildContext context, WidgetRef ref) async {
    if (!await requireSignIn(context, ref)) return;
    if (!context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AddressListScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.l, horizontal: AmansiSpacing.m),
      child: Center(
        child: Column(
          children: [
            const ExcludeSemantics(
              child: CustomPaint(size: NoRestaurantPainter.designSize, painter: NoRestaurantPainter()),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Text(
              l10n.noNearbyRestaurantsMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              l10n.noNearbyRestaurantsHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14),
            ),
            const SizedBox(height: AmansiSpacing.m),
            SizedBox(
              width: _buttonWidth,
              child: AmansiButton(
                label: l10n.changeDeliveryAddressAction,
                onPressed: () => _changeAddress(context, ref),
              ),
            ),
            const SizedBox(height: AmansiSpacing.s),
            AmansiTextButton(
              label: l10n.openShopTitle,
              onPressed: () => ref.read(appLinksProvider).openPage(context, '/apply/vendor'),
            ),
          ],
        ),
      ),
    );
  }
}
