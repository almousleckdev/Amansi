import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/dining_room_view.dart';

class DiningRoomScreen extends StatelessWidget {
  const DiningRoomScreen({super.key, required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AmansiColors.surfaceMuted,
    appBar: AmansiAppBar(title: AppLocalizations.of(context).roomTitle),
    body: DiningRoomView(locationId: locationId),
  );
}
