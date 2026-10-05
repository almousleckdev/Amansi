import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/delivery_dto.dart';
import '../../../dispatch/data/offer_dto.dart';
import '../../../dispatch/data/presence_dto.dart';
import 'active_delivery_card.dart';
import 'home_message_card.dart';
import 'offer_card.dart';

class HomeOfferSection extends StatelessWidget {
  const HomeOfferSection({
    super.key,
    required this.presence,
    required this.offer,
    required this.delivery,
    required this.busy,
    required this.onGoOnline,
    required this.onAccept,
    required this.onDecline,
    required this.onOpenOffer,
    required this.onOpenDelivery,
  });

  final PresenceDto presence;
  final OfferDto? offer;
  final DeliveryDto? delivery;
  final bool busy;
  final VoidCallback onGoOnline;
  final ValueChanged<OfferDto> onAccept;
  final ValueChanged<OfferDto> onDecline;
  final ValueChanged<OfferDto> onOpenOffer;
  final ValueChanged<DeliveryDto> onOpenDelivery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
    if (presence.isOnline) {
      return HomeMessageCard(icon: AmansiIcons.deliveries, title: l10n.noOffersTitle, message: l10n.noOffersMessage);
    }
    return HomeMessageCard(
      icon: AmansiIcons.rider,
      title: l10n.offlineTitle,
      message: l10n.offlineMessage,
      action: SizedBox(
        width: double.infinity,
        child: AmansiButton(label: l10n.goOnlineAction, pill: true, loading: busy, onPressed: onGoOnline),
      ),
    );
  }
}
