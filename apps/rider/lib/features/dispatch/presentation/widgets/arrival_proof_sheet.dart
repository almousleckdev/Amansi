import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../providers/arrival_photo_camera_provider.dart';
import 'arrival_photo_field.dart';
import 'delivery_code_failure.dart';
import 'delivery_code_sheet.dart';

class ArrivalProofSheet extends ConsumerStatefulWidget {
  const ArrivalProofSheet({
    super.key,
    required this.onSubmit,
    required this.onCallSupport,
    required this.onChatSupport,
  });

  final Future<DeliveryCodeFailure?> Function(String code, String photoPath) onSubmit;
  final VoidCallback onCallSupport;
  final VoidCallback onChatSupport;

  @override
  ConsumerState<ArrivalProofSheet> createState() => _ArrivalProofSheetState();
}

class _ArrivalProofSheetState extends ConsumerState<ArrivalProofSheet> {
  String? _photoPath;

  Future<void> _takePhoto() async {
    try {
      final path = await ref.read(arrivalPhotoCameraProvider)();
      if (path != null && mounted) setState(() => _photoPath = path);
    } on PlatformException {
      if (!mounted) return;
      showAmansiMessage(context, AppLocalizations.of(context).arrivalProofCameraFailed, tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photoPath = _photoPath;
    return DeliveryCodeSheet(
      title: l10n.arrivalProofTitle,
      message: l10n.arrivalProofMessage,
      proof: ArrivalPhotoField(photoPath: photoPath, onTap: _takePhoto),
      onSubmit: photoPath == null ? null : (code) => widget.onSubmit(code, photoPath),
      onCallSupport: widget.onCallSupport,
      onChatSupport: widget.onChatSupport,
    );
  }
}
