import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/team_role.dart';
import '../providers/team_provider.dart';
import '../team_role_label.dart';

class AddMemberScreen extends ConsumerStatefulWidget {
  const AddMemberScreen({super.key, required this.canAssignRoles});

  final bool canAssignRoles;

  @override
  ConsumerState<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends ConsumerState<AddMemberScreen> with ApiActionRunner {
  static const _shortestPassword = 8;

  final _phone = TextEditingController();
  final _password = TextEditingController();
  TeamRole _role = TeamRole.staff;
  bool _submitted = false;

  bool get _phoneIsWrong => !isValidMaliPhoneDigits(_phone.text);

  bool get _passwordIsShort => _password.text.length < _shortestPassword;

  @override
  void initState() {
    super.initState();
    for (final field in [_phone, _password]) {
      field.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    setState(() => _submitted = true);
    if (_phoneIsWrong || _passwordIsShort) return;
    final l10n = AppLocalizations.of(context);
    final added = await run(
      () => ref
          .read(teamProvider.notifier)
          .apply((team) => team.add(phoneNumber: toE164(_phone.text), password: _password.text, role: _role)),
      refusedMessage: l10n.memberPhoneTaken,
    );
    if (!added || !mounted) return;
    showAmansiMessage(context, l10n.memberAddedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiAuthLayout(
      title: l10n.addMemberTitle,
      description: l10n.addMemberMessage,
      children: [
        PhoneNumberField(
          controller: _phone,
          placeholder: l10n.memberPhoneHint,
          autofocus: true,
          errorText: _submitted && _phoneIsWrong ? l10n.businessPhoneInvalid : null,
        ),
        const SizedBox(height: AmansiSpacing.m),
        PasswordField(
          controller: _password,
          placeholder: l10n.temporaryPasswordHint,
          textInputAction: TextInputAction.done,
          errorText: _submitted && _passwordIsShort ? SignInStrings.of(context).passwordTooShort : null,
        ),
        const SizedBox(height: AmansiSpacing.m),
        if (widget.canAssignRoles)
          for (final role in TeamRole.assignable)
            AmansiSelectionTile(
              title: teamRoleLabel(l10n, role),
              selected: role == _role,
              multiple: false,
              onChanged: busy ? null : () => setState(() => _role = role),
            ),
        Text(
          _role == TeamRole.manager ? l10n.managerRoleMessage : l10n.staffRoleMessage,
          style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
        ),
        const SizedBox(height: AmansiSpacing.l),
        AmansiButton(label: l10n.addMemberAction, loading: busy, onPressed: busy ? null : _add),
      ],
    );
  }
}
