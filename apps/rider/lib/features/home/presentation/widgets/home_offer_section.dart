import 'package:flutter/material.dart';

import '../../../dispatch/data/delivery_dto.dart';
import '../../../dispatch/data/offer_dto.dart';
import '../../../dispatch/data/presence_dto.dart';
import 'active_delivery_card.dart';
import 'offer_card.dart';

class HomeOfferSection extends StatelessWidget {
  const HomeOfferSection({
    super.key,
    required this.presence,
    required this.offer,
    required this.delivery,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
    required this.onOpenOffer,
    required this.onOpenDelivery,
  });

  final PresenceDto presence;
  final OfferDto? offer;
  final DeliveryDto? delivery;
  final bool busy;
  final ValueChanged<OfferDto> onAccept;
  final ValueChanged<OfferDto> onDecline;
  final ValueChanged<OfferDto> onOpenOffer;
  final ValueChanged<DeliveryDto> onOpenDelivery;

  @override
  Widget build(BuildContext context) {
    final activeDelivery = delivery;
    if (activeDelivery != null) {
      return ActiveDeliveryCard(delivery: activeDelivery, onOpen: () => onOpenDelivery(activeDelivery));
    }
    final pendingOffer = offer;
    if (presence.isOnline && pendingOffer != null) {
      return OfferCard(
        offer: pendingOffer,
        busy: busy,
        onAccept: () => onAccept(pendingOffer),
        onDecline: () => onDecline(pendingOffer),
        onOpen: () => onOpenOffer(pendingOffer),
      );
    }
    return const SizedBox.shrink();
  }
}
