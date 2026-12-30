import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/team_member.dart';
import '../providers/team_provider.dart';

class MemberPasswordScreen extends ConsumerStatefulWidget {
  const MemberPasswordScreen({super.key, required this.member});

  final TeamMember member;

  @override
  ConsumerState<MemberPasswordScreen> createState() => _MemberPasswordScreenState();
}

class _MemberPasswordScreenState extends ConsumerState<MemberPasswordScreen> with ApiActionRunner {
  Future<void> _save(String password) async {
    final l10n = AppLocalizations.of(context);
    final saved = await run(
      () => ref.read(teamProvider.notifier).apply((team) => team.resetPassword(widget.member.id, password)),
      refusedMessage: l10n.teamChangedMessage,
    );
    if (!saved || !mounted) return;
    showAmansiMessage(context, l10n.passwordResetMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NewPasswordLayout(
      title: l10n.resetPasswordTitle,
      description: l10n.resetPasswordMessage(localDigitsOf(widget.member.phoneNumber)),
      saving: busy,
      onSave: (_, password) => _save(password),
    );
  }
}
