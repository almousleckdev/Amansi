import 'dart:async';

import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../providers/live_rider_provider.dart';

class RiderPositionStaleHint extends ConsumerStatefulWidget {
  const RiderPositionStaleHint({super.key, required this.deliveryId});

  static const checkEvery = Duration(seconds: 5);

  final String deliveryId;

  @override
  ConsumerState<RiderPositionStaleHint> createState() => _RiderPositionStaleHintState();
}

class _RiderPositionStaleHintState extends ConsumerState<RiderPositionStaleHint> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(RiderPositionStaleHint.checkEvery, (_) => setState(() {}));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rider = ref.watch(liveRiderProvider(widget.deliveryId)).valueOrNull;
    if (rider == null || !rider.isStale(ref.read(clockProvider)())) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AmansiSpacing.s),
      child: Text(
        AppLocalizations.of(context).trackingRiderPositionStale,
        style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
      ),
    );
  }
}
