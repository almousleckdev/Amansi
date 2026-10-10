import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/grouped_row.dart';
import '../../../../core/widgets/grouped_section.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../user_auth/presentation/screens/phone_entry_screen.dart';
import '../../../user_auth/presentation/screens/set_password_screen.dart';
import '../../data/customer_profile_dto.dart';
import '../providers/customer_profile_provider.dart';

typedef PickImage = Future<XFile?> Function();

Future<XFile?> _defaultPickImage() => ImagePicker().pickImage(source: ImageSource.gallery);

class MyAccountScreen extends ConsumerStatefulWidget {
  const MyAccountScreen({super.key, this.pickImage = _defaultPickImage});

  final PickImage pickImage;

  @override
  ConsumerState<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends ConsumerState<MyAccountScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _prefilled = false;
  bool _uploadingAvatar = false;
  bool _pickingAvatar = false;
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
    try {
      await ref.read(customerProfileRepositoryProvider).updateProfile(
            name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
            email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileSaveSuccessMessage)),
        );
      }
    } on ApiException catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorGeneric)),
        );
      }
    }
  }

  Future<void> _editField({
    required String title,
    required String hintText,
    required TextEditingController controller,
    TextInputType? keyboardType,
  }) async {
    final l10n = AppLocalizations.of(context);
    final draftController = TextEditingController(text: controller.text);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: AmansiSpacing.m,
          right: AmansiSpacing.m,
          top: AmansiSpacing.l,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + AmansiSpacing.l,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextField(
              hintText: hintText,
              controller: draftController,
              keyboardType: keyboardType,
              autofocus: true,
            ),
            const SizedBox(height: AmansiSpacing.l),
            SizedBox(
              width: double.infinity,
              child: AmansiButton(
                label: l10n.saveAction,
                onPressed: () => Navigator.of(sheetContext).pop(true),
              ),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      setState(() => controller.text = draftController.text);
      await _save();
    }
  }

  Future<void> _pickAvatar() async {
    if (_uploadingAvatar || _pickingAvatar) return;
    _pickingAvatar = true;
    setState(() => _uploadingAvatar = true);
    final l10n = AppLocalizations.of(context);
    try {
      final picked = await widget.pickImage();
      if (picked == null) return;
      final profile = await ref.read(customerProfileRepositoryProvider).replaceAvatar(picked.path);
      if (mounted) setState(() => _avatarUrl = profile.avatarUrl);
    } on ApiException catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.avatarUpdateFailedMessage)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorGeneric)),
        );
      }
    } finally {
      _pickingAvatar = false;
      if (mounted) setState(() => _uploadingAvatar = false);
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
    } on ApiException catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorGeneric)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(customerProfileProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: const AmansiBackButton(),
        title: Text(l10n.myAccountTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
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
          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const SizedBox(height: AmansiSpacing.s),
                    _buildRows(l10n),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AmansiSpacing.m),
                  child: SizedBox(
                    width: double.infinity,
                    child: AmansiButton(
                      label: l10n.logOutAction,
                      backgroundColor: AmansiColors.danger,
                      foregroundColor: Colors.white,
                      onPressed: _logOut,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRows(AppLocalizations l10n) {
    return GroupedSection(
      rows: [
        GroupedRow(
          label: l10n.avatarFieldLabel,
          onTap: _uploadingAvatar ? null : _pickAvatar,
          trailing: _uploadingAvatar
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                )
              : CircleAvatar(
                  radius: 20,
                  backgroundColor: AmansiColors.surfaceMuted,
                  backgroundImage: _avatarUrl != null ? NetworkImage(_avatarUrl!) : null,
                  child: _avatarUrl == null
                      ? const Icon(Icons.person_outline, size: 20, color: AmansiColors.primary)
                      : null,
                ),
        ),
        GroupedRow(
          label: l10n.nameFieldLabel,
          value: _nameController.text.isEmpty ? l10n.nameFieldHint : _nameController.text,
          onTap: () => _editField(
            title: l10n.nameFieldLabel,
            hintText: l10n.nameFieldHint,
            controller: _nameController,
            keyboardType: TextInputType.name,
          ),
        ),
        GroupedRow(
          label: l10n.emailFieldLabel,
          value: _emailController.text.isEmpty ? l10n.emailFieldHint : _emailController.text,
          onTap: () => _editField(
            title: l10n.emailFieldLabel,
            hintText: l10n.emailFieldHint,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),
        ),
        GroupedRow(
          label: l10n.accountPasswordLabel,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SetPasswordScreen()),
          ),
        ),
        if (_phoneNumber != null)
          GroupedRow(
            label: l10n.phoneNumberFieldLabel,
            value: _phoneNumber,
            showChevron: false,
          ),
        GroupedRow(
          label: l10n.deleteAccountAction,
          labelColor: AmansiColors.danger,
          onTap: _deleteAccount,
        ),
      ],
    );
  }
}
