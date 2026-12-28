import 'dart:async';

import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_resume_provider.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/push/alert_presenter_provider.dart';
import '../../../../core/push/rider_push_types.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer_dto.dart';
import '../providers/current_offer_provider.dart';
import '../providers/offer_ring_timing.dart';
import '../providers/silenced_offers_provider.dart';

class OfferRinger extends ConsumerStatefulWidget {
  const OfferRinger({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  ConsumerState<OfferRinger> createState() => _OfferRingerState();
}

class _OfferRingerState extends ConsumerState<OfferRinger> {
  late final StreamSubscription<void> _resumes;
  Timer? _repeat;
  OfferDto? _offer;
  DateTime? _ringsUntil;

  @override
  void initState() {
    super.initState();
    _resumes = ref.read(appResumeProvider).listen((_) => _ring());
  }

  @override
  void didUpdateWidget(OfferRinger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled && !widget.enabled) _silence();
    if (!oldWidget.enabled && widget.enabled) _follow(ref.read(currentOfferProvider).valueOrNull);
  }

  @override
  void dispose() {
    _repeat?.cancel();
    unawaited(_resumes.cancel());
    super.dispose();
  }

  bool _isSilenced(OfferDto offer) => ref.read(silencedOffersProvider).contains(offer.id);

  void _follow(OfferDto? offer) {
    if (offer == null) {
      _silence();
      return;
    }
    if (!widget.enabled || offer.id == _offer?.id || _isSilenced(offer)) return;
    final now = ref.read(clockProvider)();
    final remaining = offer.remainingAt(now);
    _repeat?.cancel();
    _offer = offer;
    _ringsUntil = now.add(remaining > Duration.zero ? remaining : OfferRingTiming.raiseAgainAfter);
    _ring();
    _repeat = Timer.periodic(OfferRingTiming.raiseAgainAfter, (_) => _ring());
  }

  void _ring() {
    final offer = _offer;
    if (offer == null || !mounted) return;
    if (_isSilenced(offer)) {
      _forget();
      return;
    }
    final remaining = _ringsUntil!.difference(ref.read(clockProvider)());
    if (remaining <= Duration.zero) {
      _repeat?.cancel();
      unawaited(ref.read(alertPresenterProvider).stopRinging());
      return;
    }
    final l10n = AppLocalizations.of(context);
    unawaited(
      ref
          .read(alertPresenterProvider)
          .show(
            PushTap(
              type: RiderPushTypes.newOffer,
              title: l10n.offerRingTitle,
              body: l10n.offerRingMessage,
              ringFor: remaining,
            ),
          ),
    );
  }

  void _silence() {
    if (_offer == null) return;
    _forget();
    unawaited(ref.read(alertPresenterProvider).stopRinging());
  }

  void _forget() {
    _repeat?.cancel();
    _repeat = null;
    _offer = null;
    _ringsUntil = null;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentOfferProvider, (_, next) {
      if (next.hasValue) _follow(next.valueOrNull);
    });
    return widget.child;
  }
}
