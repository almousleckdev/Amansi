import 'dart:async';

import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_resume_provider.dart';
import '../../../../core/push/rider_push_types.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer_dto.dart';
import '../providers/current_offer_provider.dart';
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
  late final RepeatingAlert _alert;
  OfferDto? _offer;

  @override
  void initState() {
    super.initState();
    _alert = RepeatingAlert(presenter: ref.read(alertPresenterProvider), now: ref.read(clockProvider));
    _resumes = ref.read(appResumeProvider).listen((_) => _alert.raise());
  }

  @override
  void didUpdateWidget(OfferRinger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled && !widget.enabled) _silence();
    if (!oldWidget.enabled && widget.enabled) _follow(ref.read(currentOfferProvider).valueOrNull);
  }

  @override
  void dispose() {
    _alert.forget();
    unawaited(_resumes.cancel());
    super.dispose();
  }

  bool _isSilenced(OfferDto offer) => ref.read(silencedOffersProvider).contains(offer.id);

  void _follow(OfferDto? offer) {
    if (offer == null) {
      _silence();
      return;
    }
    if (!widget.enabled || _isSilenced(offer)) return;
    final now = ref.read(clockProvider)();
    final remaining = offer.remainingAt(now);
    final hasRung = offer.id == _offer?.id;
    if (hasRung && (_alert.isRunning || remaining <= Duration.zero)) return;
    final every = RingStyle.offer.raiseAgainAfter;
    _offer = offer;
    _alert.start(
      until: now.add(remaining > Duration.zero ? remaining : every),
      every: every,
      alertFor: _alertFor,
      isAnswered: () => _isSilenced(offer),
    );
  }

  PushTap _alertFor(Duration left) {
    final l10n = AppLocalizations.of(context);
    return PushTap(
      type: RiderPushTypes.newOffer,
      title: l10n.offerRingTitle,
      body: l10n.offerRingMessage,
      ringFor: left,
    );
  }

  void _silence() {
    _offer = null;
    _alert.stop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentOfferProvider, (_, next) {
      if (next.hasValue) _follow(next.valueOrNull);
    });
    return widget.child;
  }
}
