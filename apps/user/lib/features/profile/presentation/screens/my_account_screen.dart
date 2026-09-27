import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../user_auth/presentation/screens/phone_entry_screen.dart';
import '../../../user_auth/presentation/screens/set_password_screen.dart';
import '../../data/customer_profile_dto.dart';
import '../providers/customer_profile_provider.dart';

class MyAccountScreen extends ConsumerStatefulWidget {
  const MyAccountScreen({super.key});

  @override
  ConsumerState<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends ConsumerState<MyAccountScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _saving = false;
  bool _prefilled = false;
  String? _errorText;
  String? _phoneNumber;
  String? _avatarUrl;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _prefillIfNeeded(CustomerProfileDto profile) {
    if (_prefilled) return;
    _prefilled = true;
    _nameController.text = profile.name ?? '';
    _emailController.text = profile.email ?? '';
    _phoneNumber = profile.phoneNumber;
    _avatarUrl = profile.avatarUrl;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _errorText = null;
    });
    try {
      await ref.read(customerProfileRepositoryProvider).updateProfile(
            name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
            email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
          );
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileSaveSuccessMessage)),
        );
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorText = localizeApiError(context, error);
        });
      }
    }
  }

  Future<void> _pickAvatar() async {
    final l10n = AppLocalizations.of(context);
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      final profile = await ref.read(customerProfileRepositoryProvider).replaceAvatar(picked.path);
      if (mounted) setState(() => _avatarUrl = profile.avatarUrl);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizeApiError(context, error))),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorGeneric)),
        );
      }
    }
  }

  Future<void> _logOut() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.logOutConfirmTitle,
      content: l10n.logOutConfirmContent,
      confirmText: l10n.logOutAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(authTokenStoreProvider).clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const PhoneEntryScreen()),
      (route) => false,
    );
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.deleteAccountConfirmTitle,
      content: l10n.deleteAccountConfirmContent,
      confirmText: l10n.deleteAccountAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(customerProfileRepositoryProvider).deleteAccount();
      await ref.read(authTokenStoreProvider).clear();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const PhoneEntryScreen()),
        (route) => false,
      );
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizeApiError(context, error))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(customerProfileProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        leading: const AmansiBackButton(),
        title: Text(l10n.myAccountTitle),
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator.adaptive()),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AmansiSpacing.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.errorGeneric),
                const SizedBox(height: AmansiSpacing.m),
                AmansiButton(
                  label: l10n.tryAgainAction,
                  onPressed: () => ref.invalidate(customerProfileProvider),
                ),
              ],
            ),
          ),
        ),
        data: (profile) {
          _prefillIfNeeded(profile);
          return ListView(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            children: [
              Center(
                child: GestureDetector(
                  onTap: _pickAvatar,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: AmansiColors.surfaceMuted,
                    backgroundImage: _avatarUrl != null ? NetworkImage(_avatarUrl!) : null,
                    child: _avatarUrl == null
                        ? const Icon(Icons.person_outline, size: 40, color: AmansiColors.primary)
                        : null,
                  ),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: _pickAvatar,
                  child: Text(l10n.changeAvatarAction),
                ),
              ),
              const SizedBox(height: AmansiSpacing.m),
              if (_phoneNumber != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.phone_outlined, color: AmansiColors.primary),
                  title: Text(_phoneNumber!),
                ),
              AmansiTextField(
                label: l10n.nameFieldLabel,
                hintText: l10n.nameFieldHint,
                controller: _nameController,
              ),
              const SizedBox(height: AmansiSpacing.m),
              AmansiTextField(
                label: l10n.emailFieldLabel,
                hintText: l10n.emailFieldHint,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              if (_errorText != null) ...[
                const SizedBox(height: AmansiSpacing.m),
                Text(_errorText!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: AmansiSpacing.l),
              SizedBox(
                width: double.infinity,
                child: AmansiButton(label: l10n.saveAction, loading: _saving, onPressed: _save),
              ),
              const SizedBox(height: AmansiSpacing.l),
              ListTile(
                title: Text(l10n.accountPasswordLabel),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SetPasswordScreen()),
                ),
              ),
              ListTile(
                title: Text(l10n.logOutAction),
                onTap: _logOut,
              ),
              ListTile(
                title: Text(l10n.deleteAccountAction, style: const TextStyle(color: Colors.red)),
                onTap: _deleteAccount,
              ),
            ],
          );
        },
      ),
    );
  }
}
