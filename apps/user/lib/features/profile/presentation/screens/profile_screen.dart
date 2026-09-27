import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../providers/customer_profile_provider.dart';
import 'my_account_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final platform = Theme.of(context).platform;
    final isIOS = platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    final selected = isIOS
        ? await showCupertinoModalPopup<Locale>(
            context: context,
            builder: (context) => CupertinoActionSheet(
              title: Text(l10n.languageScreenTitle),
              actions: [
                CupertinoActionSheetAction(
                  onPressed: () => Navigator.pop(context, const Locale('fr')),
                  child: Text(l10n.frenchLanguageLabel),
                ),
                CupertinoActionSheetAction(
                  onPressed: () => Navigator.pop(context, const Locale('en')),
                  child: Text(l10n.englishLanguageLabel),
                ),
              ],
              cancelButton: CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancelAction),
              ),
            ),
          )
        : await showModalBottomSheet<Locale>(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            builder: (context) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: Text(l10n.frenchLanguageLabel),
                    onTap: () => Navigator.pop(context, const Locale('fr')),
                  ),
                  ListTile(
                    title: Text(l10n.englishLanguageLabel),
                    onTap: () => Navigator.pop(context, const Locale('en')),
                  ),
                ],
              ),
            ),
          );

    if (selected != null) {
      await ref.read(localeProvider.notifier).setLocale(selected);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(customerProfileProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.profileTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          profileAsync.maybeWhen(
            data: (profile) => profile.phoneNumber != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
                    child: Row(
                      children: [
                        const Icon(Icons.phone_outlined, color: AmansiColors.primary),
                        const SizedBox(width: AmansiSpacing.s),
                        Text(profile.phoneNumber!, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline, color: AmansiColors.primary),
            title: Text(l10n.myAccountTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MyAccountScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.place_outlined, color: AmansiColors.primary),
            title: Text(l10n.myAddressesTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AddressListScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language_outlined, color: AmansiColors.primary),
            title: Text(l10n.languageFeatureLabel),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickLanguage(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: AmansiColors.primary),
            title: Text(l10n.settingsTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
