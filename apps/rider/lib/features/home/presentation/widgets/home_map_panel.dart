import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/map/map_pin.dart';
import '../../../../core/map/map_pin_kind.dart';
import '../../../../core/map/map_view_data.dart';
import '../../../../core/providers/driver_map_builder_provider.dart';
import '../../../dispatch/data/offer_dto.dart';
import '../../../dispatch/data/presence_dto.dart';
import 'notification_bell.dart';
import 'online_status_pill.dart';

class HomeMapPanel extends ConsumerWidget {
  const HomeMapPanel({
    super.key,
    required this.presence,
    required this.offer,
    required this.togglingOnline,
    required this.onToggleOnline,
    required this.onOpenNotifications,
  });

  static const height = 200.0;
  static const _defaultLatitude = 12.6392;
  static const _defaultLongitude = -8.0029;

  final PresenceDto? presence;
  final OfferDto? offer;
  final bool togglingOnline;
  final VoidCallback onToggleOnline;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = presence?.position;
    final pickup = offer?.pickup;
    final data = MapViewData(
      centerLatitude: position?.latitude ?? pickup?.latitude ?? _defaultLatitude,
      centerLongitude: position?.longitude ?? pickup?.longitude ?? _defaultLongitude,
      pins: [
        if (pickup != null) MapPin(kind: MapPinKind.restaurant, latitude: pickup.latitude, longitude: pickup.longitude),
      ],
    );
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(child: ref.watch(driverMapBuilderProvider)(data)),
          Positioned(
            left: AmansiSpacing.m,
            top: AmansiSpacing.m,
            child: OnlineStatusPill(
              online: presence?.isOnline ?? false,
              busy: togglingOnline || presence == null,
              onPressed: onToggleOnline,
            ),
          ),
          Positioned(
            right: AmansiSpacing.m,
            top: AmansiSpacing.m,
            child: NotificationBell(hasUnread: false, onPressed: onOpenNotifications),
          ),
        ],
      ),
    );
  }
}
