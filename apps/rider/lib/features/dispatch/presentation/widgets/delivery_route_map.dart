import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/map/map_route_point.dart';
import '../../../../core/providers/driver_map_builder_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/delivery_dto.dart';
import 'delivery_map_data_factory.dart';

class DeliveryRouteMap extends ConsumerWidget {
  const DeliveryRouteMap({
    super.key,
    required this.delivery,
    required this.driverPosition,
    required this.onNavigate,
    this.bottomInset = 0,
  });

  final DeliveryDto delivery;
  final MapRoutePoint? driverPosition;
  final VoidCallback onNavigate;
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = DeliveryMapDataFactory.build(delivery: delivery, driver: driverPosition, bottomInset: bottomInset);
    return Stack(
      children: [
        Positioned.fill(child: ref.watch(driverMapBuilderProvider)(data)),
        Positioned(
          right: AmansiSpacing.m,
          bottom: bottomInset + AmansiSpacing.m,
          child: AmansiCircleButton(
            icon: AmansiIcons.directions,
            tooltip: AppLocalizations.of(context).navigationAction,
            backgroundColor: AmansiColors.surface,
            iconColor: AmansiColors.primary,
            diameter: 48,
            onPressed: onNavigate,
          ),
        ),
      ],
    );
  }
}
