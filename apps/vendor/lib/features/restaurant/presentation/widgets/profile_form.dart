import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/business_profile.dart';
import '../profile_draft.dart';
import '../providers/business_profile_provider.dart';
import 'profile_details_section.dart';
import 'profile_photos_section.dart';

class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({super.key, required this.profile});

  final BusinessProfile profile;

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> with ApiActionRunner {
  late final _draft = ProfileDraft(widget.profile.details);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await run(() => ref.read(businessProfileProvider.notifier).save(_draft.details));
    if (!saved || !mounted) return;
    showAmansiMessage(context, AppLocalizations.of(context).profileSavedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => SaveScaffold(
    title: AppLocalizations.of(context).profileTitle,
    draft: _draft,
    saving: busy,
    onSave: _save,
    builder: (_) => [
      ProfilePhotosSection(profile: widget.profile),
      ProfileDetailsSection(draft: _draft, legalName: widget.profile.legalName),
    ],
  );
}
