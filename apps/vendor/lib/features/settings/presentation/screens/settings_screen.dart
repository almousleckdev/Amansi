import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_links_provider.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../account/presentation/widgets/delete_vendor_account_button.dart';
import 'change_password_screen.dart';
import 'notification_settings_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final strings = SignInStrings.of(context);
    final account = ref.watch(vendorAccountProvider).valueOrNull;
    final links = ref.watch(appLinksProvider);
    void open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.settingsTitle),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          AmansiSectionCard(
            child: Column(
              children: [
                AmansiMenuRow(
                  icon: AmansiIcons.language,
                  title: strings.languageTitle,
                  trailingText: AppLanguage.of(Localizations.localeOf(context)).label,
                  onTap: () => pickLanguage(context, onChosen: ref.read(localeProvider.notifier).choose),
                ),
                AmansiMenuRow(
                  icon: AmansiIcons.notifications,
                  title: l10n.notificationSettingsTitle,
                  onTap: () => open(const NotificationSettingsScreen()),
                ),
                AmansiMenuRow(
                  icon: AmansiIcons.shield,
                  title: l10n.changePasswordTitle,
                  onTap: () => open(const ChangePasswordScreen()),
                ),
              ],
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiSectionCard(
            child: Column(
              children: [
                AmansiMenuRow(
                  icon: AmansiIcons.support,
                  title: l10n.contactAction,
                  onTap: () => unawaited(links.openHelp(context, contactOnly: true)),
                ),
                AmansiMenuRow(
                  icon: AmansiIcons.document,
                  title: strings.terms,
                  onTap: () => unawaited(links.openPage(context, '/legal/terms')),
                ),
                AmansiMenuRow(
                  icon: AmansiIcons.document,
                  title: strings.privacy,
                  onTap: () => unawaited(links.openPage(context, '/legal/privacy')),
                ),
              ],
            ),
          ),
          const SizedBox(height: AmansiSpacing.l),
          SignOutButton(onSignOut: ref.read(sessionProvider.notifier).signOut),
          if (account != null) ...[
            const SizedBox(height: AmansiSpacing.m),
            DeleteVendorAccountButton(account: account),
          ],
        ],
      ),
    );
  }
}
