import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/settings_tiles.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../earnings/presentation/screens/payout_account_screen.dart';
import '../../../notifications/presentation/screens/notification_settings_screen.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../support/presentation/screens/support_screen.dart';
import '../../data/driver_me_dto.dart';
import '../providers/profile_provider.dart';
import 'documents_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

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
    final answer = ref.watch(profileProvider);
    final profile = answer.valueOrNull;
    return AmansiProfilePage(
      header: AmansiProfileHeader(
        imageUrl: profile?.profilePhotoUrl,
        title: switch (profile) {
          null => null,
          final known when known.fullName.isEmpty => known.phoneNumber,
          final known => known.fullName,
        },
        subtitle: profile == null
            ? null
            : Text(profile.phoneNumber, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
        onTap: profile == null ? null : () => _open(context, const EditProfileScreen()),
      ),
      sections: [
        if (profile != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
            child: Column(
              children: [
                AmansiFactRow(
                  label: l10n.availabilityTitle,
                  value: profile.isOnline ? l10n.statusOnline : l10n.statusOffline,
                ),
                if (profile.vehicleType != null)
                  AmansiFactRow(label: l10n.myVehicle, value: _vehicleSummary(l10n, profile)),
                AmansiFactRow(
                  label: l10n.documentsTitle,
                  value: profile.isApproved ? l10n.documentsVerified : l10n.documentsPending,
                ),
              ],
            ),
          )
        else if (answer.hasError)
          ErrorRetryView(error: answer.error!, onRetry: () => ref.invalidate(profileProvider)),
        AmansiFeatureSection(
          title: l10n.myAccountSection,
          tiles: [
            AmansiFeatureTile(
              icon: AmansiIcons.edit,
              label: l10n.editProfileRow,
              onTap: () => _open(context, const EditProfileScreen()),
            ),
            AmansiFeatureTile(
              icon: AmansiIcons.document,
              label: l10n.myDocumentsTile,
              onTap: () => _open(context, const DocumentsScreen()),
            ),
            AmansiFeatureTile(
              icon: AmansiIcons.wallet,
              label: l10n.payoutAccountTitle,
              onTap: () => _open(context, const PayoutAccountScreen()),
            ),
            AmansiFeatureTile(
              icon: AmansiIcons.notifications,
              label: l10n.notificationsTitle,
              onTap: () => _open(context, const NotificationsScreen()),
            ),
            AmansiFeatureTile(
              icon: AmansiIcons.settings,
              label: l10n.notificationSettingsTitle,
              onTap: () => _open(context, const NotificationSettingsScreen()),
            ),
          ],
        ),
        AmansiFeatureSection(
          title: l10n.helpAndSettingsSection,
          tiles: [
            AmansiFeatureTile(
              icon: AmansiIcons.support,
              label: l10n.helpAndSupport,
              onTap: () => _open(context, const SupportScreen()),
            ),
            ...settingsTiles(context, ref),
            AmansiFeatureTile(
              icon: AmansiIcons.delete,
              label: SignInStrings.of(context).deleteAccount,
              color: AmansiColors.danger,
              onTap: () => _deleteAccount(context, ref),
            ),
          ],
        ),
      ],
      footer: SignOutButton(onSignOut: ref.read(sessionProvider.notifier).signOut),
    );
  }
}
