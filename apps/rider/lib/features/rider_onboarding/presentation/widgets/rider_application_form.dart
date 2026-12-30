import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/driver_profile_dto.dart';
import '../providers/rider_application_provider.dart';
import '../providers/rider_onboarding_provider.dart';
import '../rider_application_draft.dart';
import '../screens/steps/set_password_step.dart';
import 'application_details_section.dart';
import 'application_documents_section.dart';
import 'required_documents.dart';

class RiderApplicationForm extends ConsumerStatefulWidget {
  const RiderApplicationForm({
    super.key,
    required this.token,
    required this.profile,
    this.phoneNumber,
    this.correcting = false,
    this.picker = const DocumentPathPicker(),
  });

  final String token;
  final DriverProfileDto profile;
  final String? phoneNumber;
  final bool correcting;
  final DocumentPathPicker picker;

  @override
  ConsumerState<RiderApplicationForm> createState() => _RiderApplicationFormState();
}

class _RiderApplicationFormState extends ConsumerState<RiderApplicationForm> {
  late final _draft = RiderApplicationDraft(widget.profile, today: ref.read(clockProvider));

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _upload(String type) async {
    final path = await widget.picker.pick(context);
    if (path == null || !mounted) return;
    await ref.read(riderApplicationProvider(widget.token).notifier).uploadDocument(type, path);
  }

  Future<void> _submit() async {
    final notifier = ref.read(riderApplicationProvider(widget.token).notifier);
    final navigator = Navigator.of(context);
    if (!widget.correcting) {
      final saved = await notifier.save(_draft.toApplication());
      if (saved && mounted) await navigator.push(MaterialPageRoute<void>(builder: (_) => const SetPasswordStep()));
      return;
    }
    final resubmitted = await notifier.resubmit(_draft.toApplication());
    if (!resubmitted || !mounted) return;
    ref.read(riderOnboardingProvider.notifier).markResubmitted();
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(riderApplicationProvider(widget.token), (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        showAmansiMessage(context, localizeApiError(context, next.error!), tone: AmansiMessageTone.error);
      }
    });
    final state = ref.watch(riderApplicationProvider(widget.token));
    final uploaded = {...widget.profile.documentUrls.keys, ...state.uploadedUrls.keys};

    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) => ApplicationFormLayout(
        submitLabel: widget.correcting ? l10n.resubmitSubmitAction : l10n.onbContinue,
        saving: state.saving,
        complete: _draft.isComplete && uploaded.containsAll(RequiredDocuments.typesFor(_draft.vehicle)),
        onIncomplete: _draft.showProblems,
        onSubmit: state.busy ? null : _submit,
        children: [
          if (widget.correcting) ...[
            const SizedBox(height: AmansiSpacing.s),
            AmansiReasonCard(title: l10n.resubmitReasonTitle, reason: widget.profile.statusReason),
            const SizedBox(height: AmansiSpacing.m),
            Text(l10n.resubmitIntro, style: const TextStyle(color: AmansiColors.textMuted, height: 1.4)),
          ],
          ApplicationDetailsSection(draft: _draft, phoneNumber: widget.phoneNumber),
          ApplicationDocumentsSection(
            vehicle: _draft.vehicle,
            documentUrls: {...widget.profile.documentUrls, ...state.uploadedUrls},
            pickedPaths: state.pickedPaths,
            uploadingType: state.uploadingDocument,
            correcting: widget.correcting,
            problemsShown: _draft.problemsShown,
            onUpload: state.busy ? null : _upload,
          ),
        ],
      ),
    );
  }
}
