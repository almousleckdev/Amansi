import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/data/browsing_source.dart';
import '../../../addresses/presentation/providers/browsing_location_provider.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';

class HomeLocationLabel extends ConsumerWidget {
  const HomeLocationLabel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(browsingLocationProvider);
    final address = ref.watch(selectedAddressProvider).valueOrNull;
    final signedIn = ref.watch(isSignedInProvider);
    final source = location.valueOrNull?.source;
    if (source == null) {
      return location.hasError ? _text(l10n.errorGeneric) : const ShimmerLine(width: 120);
    }
    return _text(switch (source) {
      BrowsingSource.device => l10n.currentPositionLabel,
      BrowsingSource.searching => l10n.searchingPositionLabel,
      BrowsingSource.savedAddress => address?.shortAddress ?? l10n.guestLocationLabel,
      BrowsingSource.none => signedIn ? l10n.noSavedAddressesYet : l10n.guestLocationLabel,
    });
  }

  Widget _text(String text) => Text(
    text,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
  );
}
