import 'package:amansi_bookings/amansi_bookings.dart';

class ChosenExtras {
  ChosenExtras([Iterable<ExtraOffer> chosen = const []]) : _chosen = {for (final offer in chosen) offer.id!: offer};

  factory ChosenExtras.ofBooking(BookingDto booking) => ChosenExtras(booking.extras.map(ExtraOffer.alreadyChosen));

  final Map<String, ExtraOffer> _chosen;

  bool contains(ExtraOffer offer) => _chosen.containsKey(offer.id);

  void toggle(ExtraOffer offer) {
    if (_chosen.remove(offer.id) == null) _chosen[offer.id!] = offer;
  }

  List<ExtraOffer> shownWith(List<ExtraOffer> offered) => [
    ...offered,
    for (final kept in _chosen.values)
      if (offered.every((offer) => offer.id != kept.id)) kept,
  ];

  List<String> idsFor(DateTime day, DateTime today) => [
    for (final offer in _chosen.values)
      if (offer.canBeAskedFor(day, today)) offer.id!,
  ];
}
