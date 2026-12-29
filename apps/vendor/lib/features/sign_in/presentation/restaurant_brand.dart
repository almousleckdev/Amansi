import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/generated/app_localizations.dart';

class RestaurantBrand extends StatelessWidget {
  const RestaurantBrand({super.key});

  static const _markHeight = 52.0;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AmansiSpacing.m,
    children: [
      const AmansiElephantMark(height: _markHeight),
      Flexible(
        child: Text(
          AppLocalizations.of(context).appName,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AmansiColors.primary),
        ),
      ),
    ],
  );
}
