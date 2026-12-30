import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/document_picker_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/business_image.dart';
import '../../data/business_profile.dart';
import '../providers/business_profile_provider.dart';

class ProfilePhotosSection extends ConsumerStatefulWidget {
  const ProfilePhotosSection({super.key, required this.profile});

  final BusinessProfile profile;

  @override
  ConsumerState<ProfilePhotosSection> createState() => _ProfilePhotosSectionState();
}

class _ProfilePhotosSectionState extends ConsumerState<ProfilePhotosSection> with ApiActionRunner {
  BusinessImage? _sending;

  Future<void> _send(BusinessImage image, String message, Future<void> Function() action) async {
    setState(() => _sending = image);
    final sent = await run(action);
    if (sent && mounted) showAmansiMessage(context, message, tone: AmansiMessageTone.success);
  }

  Future<void> _replace(BusinessImage image) async {
    final path = await ref.read(documentPickerProvider).pick(context, allowPdf: false);
    if (path == null || !mounted) return;
    await _send(
      image,
      AppLocalizations.of(context).photoSavedMessage,
      () => ref.read(businessProfileProvider.notifier).replaceImage(image, path),
    );
  }

  Future<void> _changeCover() async {
    if (widget.profile.coverUrl == null) return _replace(BusinessImage.cover);
    final l10n = AppLocalizations.of(context);
    final replaces = await showAmansiChoiceSheet(
      context: context,
      title: l10n.coverLabel,
      cancelLabel: l10n.cancelAction,
      choices: [
        AmansiChoice(value: true, label: l10n.replacePhotoAction),
        AmansiChoice(value: false, label: l10n.removePhotoAction),
      ],
    );
    if (replaces == null || !mounted) return;
    if (replaces) return _replace(BusinessImage.cover);
    await _send(
      BusinessImage.cover,
      l10n.photoRemovedMessage,
      () => ref.read(businessProfileProvider.notifier).removeCover(),
    );
  }

  Widget _card(BusinessImage image, String title, String? url, VoidCallback onTap) => ApplicationDocumentCard(
    key: ValueKey(image),
    title: title,
    icon: AmansiIcons.camera,
    url: url,
    pickedPath: null,
    uploading: busy && _sending == image,
    missingLabel: AppLocalizations.of(context).documentOptional,
    missingIsProblem: false,
    onTap: busy ? null : onTap,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ApplicationSection(
      title: l10n.profilePhotosTitle,
      children: [
        _card(BusinessImage.logo, l10n.logoLabel, widget.profile.logoUrl, () => _replace(BusinessImage.logo)),
        _card(BusinessImage.cover, l10n.coverLabel, widget.profile.coverUrl, _changeCover),
      ],
    );
  }
}
