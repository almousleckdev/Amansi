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

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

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
      backgroundColor: AmansiColors.surfaceMuted,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const MyAccountScreen()),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.m),
                child: Row(
                  children: [
                    profileAsync.maybeWhen(
                      data: (profile) => CircleAvatar(
                        radius: 28,
                        backgroundColor: AmansiColors.surface,
                        backgroundImage: profile.avatarUrl != null
                            ? NetworkImage(profile.avatarUrl!)
                            : null,
                        child: profile.avatarUrl == null
                            ? const Icon(
                                Icons.person_outline,
                                size: 28,
                                color: AmansiColors.primary,
                              )
                            : null,
                      ),
                      orElse: () => const CircleAvatar(
                        radius: 28,
                        backgroundColor: AmansiColors.surface,
                        child: Icon(
                          Icons.person_outline,
                          size: 28,
                          color: AmansiColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AmansiSpacing.m),
                    Expanded(
                      child: profileAsync.maybeWhen(
                        data: (profile) => Text(
                          profile.phoneNumber ?? l10n.myAccountTitle,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                        ),
                        orElse: () => const ShimmerLine(width: 140),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AmansiSpacing.s),
            _ProfileSection(
              title: l10n.myFeaturesTitle,
              tiles: [
                _ProfileFeatureTile(
                  icon: Icons.place_outlined,
                  label: l10n.myAddressesTitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AddressListScreen()),
                  ),
                ),
                _ProfileFeatureTile(
                  icon: Icons.favorite_border,
                  label: l10n.myFavoritesTitle,
                  onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
                ),
                _ProfileFeatureTile(
                  icon: Icons.history,
                  label: l10n.recentlyViewedTitle,
                  onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
                ),
                _ProfileFeatureTile(
                  icon: Icons.rate_review_outlined,
                  label: l10n.myReviewsTitle,
                  onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
                ),
                _ProfileFeatureTile(
                  icon: Icons.language_outlined,
                  label: l10n.languageFeatureLabel,
                  onTap: () => _pickLanguage(context, ref),
                ),
                _ProfileFeatureTile(
                  icon: Icons.receipt_long_outlined,
                  label: l10n.invoicesTitle,
                  onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
                ),
                _ProfileFeatureTile(
                  icon: Icons.card_giftcard_outlined,
                  label: l10n.rewardsTitle,
                  onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
                ),
                _ProfileFeatureTile(
                  icon: Icons.restaurant_outlined,
                  label: l10n.cutleryPreferencesTitle,
                  onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.m),
            _ProfileSection(
              title: l10n.myServicesTitle,
              tiles: [
                _ProfileFeatureTile(
                  icon: Icons.help_outline,
                  label: l10n.helpFeedbackTitle,
                  onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
                ),
                _ProfileFeatureTile(
                  icon: Icons.support_agent_outlined,
                  label: l10n.customerSupportTitle,
                  onTap: () => _showComingSoon(context, l10n.featureComingSoonMessage),
                ),
                _ProfileFeatureTile(
                  icon: Icons.settings_outlined,
                  label: l10n.settingsTitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.title, required this.tiles});

  final String title;
  final List<_ProfileFeatureTile> tiles;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: AmansiSpacing.m),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AmansiSpacing.m,
            childAspectRatio: 0.85,
            children: tiles,
          ),
        ],
      ),
    );
  }
}

class _ProfileFeatureTile extends StatelessWidget {
  const _ProfileFeatureTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AmansiColors.primary, size: 26),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
