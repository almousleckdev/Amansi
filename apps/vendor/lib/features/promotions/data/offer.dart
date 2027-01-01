import 'offer_action.dart';
import 'offer_details.dart';
import 'offer_kind.dart';
import 'offer_period.dart';
import 'offer_record.dart';
import 'offer_shelf.dart';
import 'offer_status.dart';

abstract class Offer {
  const Offer(this.record);

  final OfferRecord record;

  OfferDetails get details;

  String get title;

  String? get description;

  OfferKind get kind => details.kind;

  OfferPeriod get period => details.period;

  bool get canEdit => const {OfferStatus.draft, OfferStatus.paused, OfferStatus.rejected}.contains(record.status);

  bool hasPassedAt(DateTime now) => !period.end.isAfter(now);

  bool isOverAt(DateTime now) => record.status == OfferStatus.ended || hasPassedAt(now);

  OfferShelf shelfAt(DateTime now) {
    if (isOverAt(now)) return OfferShelf.over;
    if (record.status != OfferStatus.active) return OfferShelf.offline;
    return period.start.isAfter(now) ? OfferShelf.soon : OfferShelf.running;
  }

  List<OfferAction> get actions => switch (record.status) {
    OfferStatus.draft || OfferStatus.rejected => const [OfferAction.submit, OfferAction.end],
    OfferStatus.active => const [OfferAction.pause, OfferAction.end],
    OfferStatus.paused when !record.pausedByPlatform => const [OfferAction.resume, OfferAction.end],
    OfferStatus.paused => const [OfferAction.end],
    OfferStatus.ended => const [],
  };
}
