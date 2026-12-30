import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_account.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../notifications/presentation/open_notifications.dart';
import '../../../notifications/presentation/providers/unread_count_provider.dart';
import '../../data/restaurant_location.dart';
import '../providers/current_location_provider.dart';
import '../providers/locations_provider.dart';
import '../providers/selected_location_id_provider.dart';
import 'today_figures.dart';

class RestaurantHeader extends ConsumerWidget {
  const RestaurantHeader({super.key, required this.account});

  final VendorAccount account;

  Future<void> _choose(BuildContext context, WidgetRef ref, List<RestaurantLocation> locations) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showAmansiChoiceSheet(
      context: context,
      title: l10n.chooseLocationTitle,
      cancelLabel: l10n.cancelAction,
      choices: [for (final location in locations) AmansiChoice(value: location.id, label: location.name)],
    );
    if (chosen != null && context.mounted) ref.read(selectedLocationIdProvider.notifier).state = chosen;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locations = ref.watch(locationsProvider).valueOrNull ?? const <RestaurantLocation>[];
    final location = ref.watch(currentLocationProvider);
    final hasChoice = locations.length > 1;
    return ColoredBox(
      color: AmansiColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AmansiAvatar(imageUrl: account.logoUrl, size: 48, placeholder: AmansiIcons.storefront),
                  const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.businessName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AmansiColors.surface,
                          ),
                        ),
                        if (location != null)
                          AmansiTappable(
                            onTap: hasChoice ? () => _choose(context, ref, locations) : null,
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    location.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 14, color: AmansiColors.surface),
                                  ),
                                ),
                                if (hasChoice)
                                  const AmansiIcon(AmansiIcons.chevronDown, size: 18, color: AmansiColors.surface),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AmansiSpacing.s),
                  AmansiNotificationBell(
                    unreadCount: ref.watch(unreadCountProvider).valueOrNull ?? 0,
                    tooltip: l10n.notificationsTitle,
                    onPressed: () => openNotifications(context),
                  ),
                ],
              ),
              if (account.can(VendorPermission.financeRead)) ...[
                const SizedBox(height: AmansiSpacing.m),
                const Align(alignment: Alignment.centerLeft, child: TodayFigures()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
