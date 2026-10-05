import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'countdown_format.dart';

class OfferCountdownHeader extends ConsumerStatefulWidget {
  const OfferCountdownHeader({super.key, required this.expiresAt, required this.onClose, required this.onExpired});

  final DateTime expiresAt;
  final VoidCallback onClose;
  final VoidCallback onExpired;

  @override
  ConsumerState<OfferCountdownHeader> createState() => _OfferCountdownHeaderState();
}

class _OfferCountdownHeaderState extends ConsumerState<OfferCountdownHeader> {
  Timer? _ticker;
  bool _expiredReported = false;

  Duration get _remaining {
    final remaining = widget.expiresAt.difference(ref.read(clockProvider)());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    setState(() {});
    if (_remaining == Duration.zero && !_expiredReported) {
      _expiredReported = true;
      widget.onExpired();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: AmansiColors.primary,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AmansiSpacing.xs, AmansiSpacing.xs, AmansiSpacing.xs, AmansiSpacing.l),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AmansiIconButton(
                    icon: AmansiIcons.close,
                    color: AmansiColors.surface,
                    tooltip: l10n.closeTooltip,
                    onPressed: widget.onClose,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatCountdown(_remaining),
                      style: const TextStyle(
                        color: AmansiColors.surface,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      l10n.timeRemaining,
                      style: const TextStyle(color: AmansiColors.surface, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
