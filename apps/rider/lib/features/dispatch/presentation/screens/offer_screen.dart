import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/map/map_pin.dart';
import '../../../../core/map/map_pin_kind.dart';
import '../../../../core/map/map_route_point.dart';
import '../../../../core/map/map_view_data.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/driver_map_builder_provider.dart';
import '../../data/offer_dto.dart';
import '../providers/current_offer_provider.dart';
import '../providers/dispatch_actions.dart';
import '../widgets/offer_countdown_header.dart';
import '../widgets/offer_details_card.dart';
import 'active_delivery_screen.dart';

class OfferScreen extends ConsumerStatefulWidget {
  const OfferScreen({super.key, required this.offerId});

  final String offerId;

  @override
  ConsumerState<OfferScreen> createState() => _OfferScreenState();
}

class _OfferScreenState extends ConsumerState<OfferScreen> {
  bool _busy = false;
  bool _leaving = false;

  void _leave(String? message) {
    if (_leaving || !mounted) return;
    _leaving = true;
    if (message != null) showAmansiMessage(context, message, tone: AmansiMessageTone.error);
    Navigator.of(context).pop();
  }

  Future<void> _accept(OfferDto offer) async {
    setState(() => _busy = true);
    try {
      await ref.read(dispatchActionsProvider).acceptOffer(offer.id);
      if (!mounted) return;
      await Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute<void>(builder: (_) => const ActiveDeliveryScreen()));
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        _leave(localizeApiError(context, error));
      }
    }
  }

  Future<void> _decline(OfferDto offer) async {
    setState(() => _busy = true);
    try {
      await ref.read(dispatchActionsProvider).declineOffer(offer.id);
      _leave(null);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentOfferProvider, (_, next) {
      if (next.hasValue && next.valueOrNull?.id != widget.offerId && !_busy) _leave(null);
    });
    final current = ref.watch(currentOfferProvider).valueOrNull;
    final offer = current?.id == widget.offerId ? current : null;
    if (offer == null) {
      return const Scaffold(
        backgroundColor: AmansiColors.surface,
        body: SafeArea(
          child: Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        ),
      );
    }
    final data = MapViewData(
      centerLatitude: (offer.pickup.latitude + offer.dropoff.latitude) / 2,
      centerLongitude: (offer.pickup.longitude + offer.dropoff.longitude) / 2,
      pins: [
        MapPin(kind: MapPinKind.restaurant, latitude: offer.pickup.latitude, longitude: offer.pickup.longitude),
        MapPin(kind: MapPinKind.customer, latitude: offer.dropoff.latitude, longitude: offer.dropoff.longitude),
      ],
      route: [
        MapRoutePoint(latitude: offer.pickup.latitude, longitude: offer.pickup.longitude),
        MapRoutePoint(latitude: offer.dropoff.latitude, longitude: offer.dropoff.longitude),
      ],
      showDriverLocation: false,
    );
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: Column(
        children: [
          OfferCountdownHeader(
            expiresAt: offer.expiresAt,
            onClose: () => _leave(null),
            onExpired: () {
              ref.invalidate(currentOfferProvider);
              _leave(null);
            },
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: ref.watch(driverMapBuilderProvider)(data)),
                Positioned(
                  left: AmansiSpacing.m,
                  right: AmansiSpacing.m,
                  bottom: AmansiSpacing.m,
                  child: SafeArea(
                    top: false,
                    child: OfferDetailsCard(
                      offer: offer,
                      busy: _busy,
                      onAccept: () => _accept(offer),
                      onDecline: () => _decline(offer),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
