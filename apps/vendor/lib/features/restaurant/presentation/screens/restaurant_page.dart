import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/vendor_tab.dart';
import '../../../../app/vendor_tab_provider.dart';
import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_account.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../bookings/presentation/providers/waiting_bookings_provider.dart';
import '../../../bookings/presentation/screens/bookings_screen.dart';
import '../../../deliveries/presentation/screens/deliveries_screen.dart';
import '../../../messages/presentation/open_support_chat.dart';
import '../../../money/presentation/screens/earnings_screen.dart';
import '../../../money/presentation/screens/payments_screen.dart';
import '../../../money/presentation/screens/sales_screen.dart';
import '../../../money/presentation/screens/subscription_screen.dart';
import '../../../promotions/presentation/screens/promotions_screen.dart';
import '../../../reviews/presentation/providers/rating_summary_provider.dart';
import '../../../reviews/presentation/screens/reviews_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../team/presentation/screens/team_screen.dart';
import '../../data/restaurant_location.dart';
import '../providers/current_location_provider.dart';
import '../providers/day_figures_provider.dart';
import '../providers/locations_provider.dart';
import '../widgets/ordering_status_card.dart';
import '../widgets/restaurant_header.dart';
import 'addresses_screen.dart';
import 'business_profile_screen.dart';
import 'opening_hours_screen.dart';

class RestaurantPage extends ConsumerStatefulWidget {
  const RestaurantPage({super.key});

  @override
  ConsumerState<RestaurantPage> createState() => _RestaurantPageState();
}

class _RestaurantPageState extends ConsumerState<RestaurantPage> with PeriodicRefresh {
  @override
  void refreshFromServer() {
    if (ref.read(vendorTabProvider) != VendorTab.restaurant || !ref.read(appInForegroundProvider)()) return;
    unawaited(_refresh());
  }

  Future<void> _refresh() => Future.wait([
    ref.read(locationsProvider.notifier).refreshQuietly(),
    if (ref.read(vendorAccountProvider).valueOrNull?.can(VendorPermission.financeRead) ?? false) ...[
      ref.read(dayFiguresProvider.notifier).refreshQuietly(),
      ref.read(ratingSummaryProvider.notifier).refreshQuietly(),
    ],
    if (ref.exists(waitingBookingsProvider)) ref.read(waitingBookingsProvider.notifier).refreshQuietly(),
  ]);

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  List<AmansiFeatureTile> _tiles(VendorAccount account, RestaurantLocation? location) {
    final l10n = AppLocalizations.of(context);
    return [
      if (account.can(VendorPermission.bookingRead))
        AmansiFeatureTile(
          icon: AmansiIcons.calendar,
          label: l10n.bookingsTitle,
          badgeCount: ref.watch(waitingBookingsProvider).valueOrNull ?? 0,
          onTap: () => _open(const BookingsScreen()),
        ),
      if (account.can(VendorPermission.orderRead))
        AmansiFeatureTile(
          icon: AmansiIcons.bicycle,
          label: l10n.deliveriesTitle,
          onTap: () => _open(const DeliveriesScreen()),
        ),
      if (account.can(VendorPermission.reviewRead))
        AmansiFeatureTile(icon: AmansiIcons.star, label: l10n.reviewsTitle, onTap: () => _open(const ReviewsScreen())),
      if (account.can(VendorPermission.promotionRead))
        AmansiFeatureTile(
          icon: AmansiIcons.gift,
          label: l10n.promotionsTitle,
          onTap: () => _open(const PromotionsScreen()),
        ),
      if (account.can(VendorPermission.profileUpdate))
        AmansiFeatureTile(
          icon: AmansiIcons.storefront,
          label: l10n.profileTitle,
          onTap: () => _open(const BusinessProfileScreen()),
        ),
      if (account.can(VendorPermission.locationRead))
        AmansiFeatureTile(
          icon: AmansiIcons.place,
          label: l10n.addressesTitle,
          onTap: () => _open(const AddressesScreen()),
        ),
      if (location != null && account.can(VendorPermission.locationManage))
        AmansiFeatureTile(
          icon: AmansiIcons.time,
          label: l10n.hoursTitle,
          onTap: () => _open(OpeningHoursScreen(location: location)),
        ),
      if (account.can(VendorPermission.staffRead))
        AmansiFeatureTile(icon: AmansiIcons.guests, label: l10n.teamTitle, onTap: () => _open(const TeamScreen())),
    ];
  }

  List<AmansiFeatureTile> _moneyTiles() {
    final l10n = AppLocalizations.of(context);
    return [
      AmansiFeatureTile(icon: AmansiIcons.chart, label: l10n.salesTitle, onTap: () => _open(const SalesScreen())),
      AmansiFeatureTile(
        icon: AmansiIcons.wallet,
        label: l10n.earningsTitle,
        onTap: () => _open(const EarningsScreen()),
      ),
      AmansiFeatureTile(icon: AmansiIcons.card, label: l10n.paymentsTitle, onTap: () => _open(const PaymentsScreen())),
      AmansiFeatureTile(
        icon: AmansiIcons.shield,
        label: l10n.subscriptionTitle,
        onTap: () => _open(const SubscriptionScreen()),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(vendorAccountProvider).valueOrNull;
    if (account == null) return const SizedBox.shrink();
    ref.listen(vendorTabProvider, (_, _) => refreshFromServer());
    final locations = ref.watch(locationsProvider);
    final location = ref.watch(currentLocationProvider);
    final l10n = AppLocalizations.of(context);
    final tiles = _tiles(account, location);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AmansiColors.surfaceMuted,
        body: Column(
          children: [
            RestaurantHeader(account: account),
            Expanded(
              child: AmansiRefreshableList(
                onRefresh: _refresh,
                padding: const EdgeInsets.all(AmansiSpacing.m),
                children: [
                  if (location != null)
                    OrderingStatusCard(location: location, canChange: account.can(VendorPermission.locationManage))
                  else if (locations.hasError)
                    ApiErrorRetry(error: locations.error!, onRetry: () => ref.invalidate(locationsProvider)),
                  if (tiles.isNotEmpty) ...[
                    const SizedBox(height: AmansiSpacing.m),
                    AmansiFeatureSection(title: l10n.myRestaurantTitle, tiles: tiles),
                  ],
                  if (account.can(VendorPermission.financeRead)) ...[
                    const SizedBox(height: AmansiSpacing.m),
                    AmansiFeatureSection(title: l10n.moneyTitle, tiles: _moneyTiles()),
                  ],
                  const SizedBox(height: AmansiSpacing.m),
                  AmansiFeatureSection(
                    title: l10n.helpAndSettingsTitle,
                    tiles: [
                      AmansiFeatureTile(
                        icon: AmansiIcons.support,
                        label: l10n.supportTile,
                        onTap: () => unawaited(openSupportChat(context, ref)),
                      ),
                      AmansiFeatureTile(
                        icon: AmansiIcons.settings,
                        label: l10n.settingsTitle,
                        onTap: () => _open(const SettingsScreen()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
