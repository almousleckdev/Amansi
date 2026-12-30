import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../core/session/sign_out_button.dart';
import '../../../l10n/generated/app_localizations.dart';

class RestaurantPage extends StatelessWidget {
  const RestaurantPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AmansiAppBar(title: AppLocalizations.of(context).restaurantTabLabel),
    body: ListView(padding: const EdgeInsets.all(AmansiSpacing.m), children: const [SignOutButton()]),
  );
}
