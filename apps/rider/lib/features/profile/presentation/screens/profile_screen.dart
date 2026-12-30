import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/account/ask_deletion_password.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/app_links_provider.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/menu_row.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../earnings/presentation/screens/payout_account_screen.dart';
import '../../../notifications/presentation/screens/notification_settings_screen.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../settings/presentation/actions/language_actions.dart';
import '../../../settings/presentation/providers/locale_controller.dart';
import '../../../support/presentation/screens/support_screen.dart';
import '../../data/driver_me_dto.dart';
import '../providers/profile_provider.dart';
import '../widgets/profile_header_card.dart';
import 'documents_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.logoutConfirmTitle,
      content: l10n.logoutConfirmMessage,
      confirmText: l10n.logoutAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed) await ref.read(sessionProvider.notifier).signOut();
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final password = await askDeletionPassword(context);
    if (password == null) return;
    try {
      await ref.read(sessionProvider.notifier).deleteAccount(password);
    } on ApiException catch (error) {
      if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    }
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  String _vehicleSummary(AppLocalizations l10n, DriverMeDto profile) {
    final type = switch (profile.vehicleType) {
      'BICYCLE' => l10n.vehicleBicycle,
      'MOTORCYCLE' => l10n.vehicleMotorcycle,
      'CAR' => l10n.vehicleCar,
      _ => '',
    };
    final plate = profile.plateNumber;
    return plate == null || plate.isEmpty ? type : l10n.vehicleSummary(type, plate);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final language = ref.watch(localeProvider).valueOrNull ?? LocaleController.defaultLocale;
    return RiderPage(
      title: l10n.profileTitle,
      trailing: AmansiIconButton(
        icon: AmansiIcons.settings,
        color: AmansiColors.surface,
        tooltip: l10n.languageTitle,
        onPressed: () => pickLanguage(context, ref),
      ),
      body: profile.when(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(profileProvider)),
        data: (value) => ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            ProfileHeaderCard(profile: value),
            const AmansiDivider(spacing: AmansiSpacing.m),
            MenuRow(
              icon: AmansiIcons.edit,
              title: l10n.editProfileRow,
              onTap: () => _open(context, const EditProfileScreen()),
            ),
            if (value.vehicleType != null)
              MenuRow(icon: AmansiIcons.rider, title: l10n.myVehicle, subtitle: _vehicleSummary(l10n, value)),
            MenuRow(
              icon: AmansiIcons.document,
              title: l10n.documentsTitle,
              onTap: () => _open(context, const DocumentsScreen()),
              badge: AmansiStatusPill(
                label: value.isApproved ? l10n.documentsVerified : l10n.documentsPending,
                tone: value.isApproved ? AmansiStatusTone.positive : AmansiStatusTone.neutral,
              ),
            ),
            MenuRow(
              icon: AmansiIcons.time,
              title: l10n.availabilityTitle,
              badge: AmansiStatusPill(
                label: value.isOnline ? l10n.statusOnline : l10n.statusOffline,
                tone: value.isOnline ? AmansiStatusTone.positive : AmansiStatusTone.neutral,
              ),
            ),
            MenuRow(
              icon: AmansiIcons.wallet,
              title: l10n.payoutAccountTitle,
              subtitle: 'Stripe',
              onTap: () => _open(context, const PayoutAccountScreen()),
            ),
            MenuRow(
              icon: AmansiIcons.notifications,
              title: l10n.notificationsTitle,
              onTap: () => _open(context, const NotificationsScreen()),
            ),
            MenuRow(
              icon: AmansiIcons.settings,
              title: l10n.notificationSettingsTitle,
              onTap: () => _open(context, const NotificationSettingsScreen()),
            ),
            MenuRow(
              icon: AmansiIcons.language,
              title: l10n.languageTitle,
              trailingText: language.languageCode == 'fr' ? l10n.languageFrench : l10n.languageEnglish,
              onTap: () => pickLanguage(context, ref),
            ),
            MenuRow(
              icon: AmansiIcons.support,
              title: l10n.helpAndSupport,
              onTap: () => _open(context, const SupportScreen()),
            ),
            MenuRow(
              icon: AmansiIcons.document,
              title: l10n.termsTitle,
              onTap: () => ref.read(appLinksProvider).openPage(context, '/legal/terms'),
            ),
            MenuRow(
              icon: AmansiIcons.document,
              title: l10n.privacyPolicy,
              onTap: () => ref.read(appLinksProvider).openPage(context, '/legal/privacy'),
            ),
            MenuRow(
              icon: AmansiIcons.logout,
              title: l10n.logoutAction,
              destructive: true,
              onTap: () => _logout(context, ref),
            ),
            MenuRow(
              icon: AmansiIcons.delete,
              title: l10n.deleteAccountAction,
              destructive: true,
              onTap: () => _deleteAccount(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
