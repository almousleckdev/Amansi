import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/network/api_error_retry.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../table_service/presentation/widgets/staff_cash_card.dart';
import '../../data/team_authority.dart';
import '../../data/team_member.dart';
import '../../data/team_repository.dart';
import '../../data/team_role.dart';
import '../providers/team_provider.dart';
import '../team_action.dart';
import '../widgets/team_member_row.dart';
import 'add_member_screen.dart';
import 'member_password_screen.dart';

class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key});

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> with ApiActionRunner {
  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _manage(TeamAuthority authority, TeamMember member) async {
    final l10n = AppLocalizations.of(context);
    final phone = localDigitsOf(member.phoneNumber);
    final action = await showAmansiChoiceSheet(
      context: context,
      title: phone,
      cancelLabel: l10n.cancelAction,
      choices: [
        for (final action in TeamAction.allowed(authority, member))
          AmansiChoice(value: action, label: action.label(l10n)),
      ],
    );
    if (action == null || !mounted) return;
    if (action == TeamAction.resetPassword) return _open(MemberPasswordScreen(member: member));
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: action.question(l10n, phone),
      content: action.consequence(l10n, phone),
      confirmText: action.label(l10n),
      cancelText: l10n.cancelAction,
      isDestructive: action.isDestructive,
    );
    if (!confirmed || !mounted) return;
    final done = await run(
      () => ref.read(teamProvider.notifier).apply((team) => _send(team, action, member.id)),
      refusedMessage: l10n.teamChangedMessage,
    );
    if (done && mounted) showAmansiMessage(context, l10n.teamUpdatedMessage, tone: AmansiMessageTone.success);
  }

  Future<void> _send(TeamRepository team, TeamAction action, String memberId) => switch (action) {
    TeamAction.makeManager => team.changeRole(memberId, TeamRole.manager),
    TeamAction.makeStaff => team.changeRole(memberId, TeamRole.staff),
    TeamAction.deactivate => team.setActive(memberId, active: false),
    TeamAction.reactivate => team.setActive(memberId, active: true),
    TeamAction.remove => team.remove(memberId),
    TeamAction.resetPassword => throw ArgumentError.value(action, 'action', 'needs a new password'),
  };

  Widget _list(List<TeamMember> members, TeamAuthority authority) {
    final l10n = AppLocalizations.of(context);
    return AmansiRefreshableList(
      onRefresh: ref.read(teamProvider.notifier).refreshQuietly,
      children: [
        if (authority.canAssignRoles)
          const Padding(
            padding: EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s),
            child: StaffCashCard(),
          ),
        if (members.isEmpty)
          AmansiEmptyState(icon: AmansiIcons.guests, title: l10n.teamEmptyTitle, message: l10n.teamEmptyMessage),
        for (final member in members)
          TeamMemberRow(
            key: ValueKey(member.id),
            member: member,
            isSelf: authority.isSelf(member),
            onTap: authority.canManage(member) && !busy ? () => _manage(authority, member) : null,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final account = ref.watch(vendorAccountProvider).valueOrNull;
    if (account == null) return const SizedBox.shrink();
    final authority = TeamAuthority(account);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.teamTitle),
      body: ref
          .watch(teamProvider)
          .when(
            loading: () => const ShimmerListView(),
            error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(teamProvider)),
            data: (members) => _list(members, authority),
          ),
      bottomNavigationBar: authority.canAdd
          ? AmansiBottomBar(
              child: ActionButton(
                label: l10n.addMemberAction,
                onPressed: () => _open(AddMemberScreen(canAssignRoles: authority.canAssignRoles)),
              ),
            )
          : null,
    );
  }
}
