import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer.dart';
import '../../data/offer_status.dart';

class OfferStatusPill extends ConsumerWidget {
  const OfferStatusPill({super.key, required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final kind = offer.kind.name;
    final (label, tone) = switch (offer.record.status) {
      OfferStatus.draft => (l10n.offerDraftStatus, AmansiStatusTone.neutral),
      OfferStatus.pendingApproval => (l10n.offerPendingStatus, AmansiStatusTone.warning),
      OfferStatus.active when !offer.period.end.isAfter(now) => (
        l10n.offerExpiredStatus(kind),
        AmansiStatusTone.neutral,
      ),
      OfferStatus.active when offer.period.start.isAfter(now) => (l10n.offerScheduledStatus, AmansiStatusTone.neutral),
      OfferStatus.active => (l10n.offerActiveStatus, AmansiStatusTone.positive),
      OfferStatus.paused => (l10n.statusPaused, AmansiStatusTone.warning),
      OfferStatus.ended => (l10n.offerEndedStatus(kind), AmansiStatusTone.neutral),
      OfferStatus.rejected => (l10n.offerRejectedStatus(kind), AmansiStatusTone.negative),
    };
    return AmansiStatusPill(label: label, tone: tone);
  }
}
