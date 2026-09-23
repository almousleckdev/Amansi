import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../providers/auth_notifier.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/presentation/screens/home_screen.dart';


class SetInitialPasswordScreen extends ConsumerStatefulWidget {
  const SetInitialPasswordScreen({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  ConsumerState<SetInitialPasswordScreen> createState() => _SetInitialPasswordScreenState();
}

class _SetInitialPasswordScreenState extends ConsumerState<SetInitialPasswordScreen> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _newPasswordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final l10n = AppLocalizations.of(context);
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    setState(() {
      _newPasswordError = newPassword.length < 8 ? l10n.passwordTooShort : null;
      _confirmPasswordError = confirmPassword != newPassword
          ? l10n.passwordsDoNotMatch
          : null;
    });
    
    if (_newPasswordError != null || _confirmPasswordError != null) return;

    await ref.read(authNotifierProvider.notifier).createInitialPassword(
      widget.phoneNumber, 
      newPassword,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.successEvent == 'createInitialPassword') {
        ref.read(authNotifierProvider.notifier).clearSuccess();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
    });
    
    final l10n = AppLocalizations.of(context);
    
    final String? displayConfirmError = authState.error != null 
        ? localizeApiError(context, authState.error!) 
        : _confirmPasswordError;

    return AmansiScaffold(
      title: l10n.setPasswordTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AmansiSpacing.l,
          vertical: AmansiSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.setPasswordDescription,
              style: const TextStyle(color: AmansiColors.textMuted),
            ),
            const SizedBox(height: AmansiSpacing.l),
            PasswordField(
              controller: _newPasswordController,
              placeholder: l10n.newPasswordHint,
              errorText: _newPasswordError,
              autofocus: true,
            ),
            const SizedBox(height: AmansiSpacing.m),
            PasswordField(
              controller: _confirmPasswordController,
              placeholder: l10n.confirmPasswordHint,
              errorText: displayConfirmError,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _handleSave(),
            ),
            const SizedBox(height: AmansiSpacing.l),
            AmansiButton(
              label: l10n.savePasswordButton,
              loading: authState.isLoading,
              onPressed: authState.isLoading ? null : _handleSave,
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiButton(
              label: l10n.skipForNow,
              secondary: true,
              onPressed: authState.isLoading
                  ? null
                  : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
