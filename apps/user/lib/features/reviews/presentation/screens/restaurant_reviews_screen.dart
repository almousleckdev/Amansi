import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/reviews_view.dart';

class RestaurantReviewsScreen extends StatelessWidget {
  const RestaurantReviewsScreen({super.key, required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: AppLocalizations.of(context).restaurantReviewsTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.m),
        child: ReviewsView(locationId: locationId),
      ),
    );
  }
}
