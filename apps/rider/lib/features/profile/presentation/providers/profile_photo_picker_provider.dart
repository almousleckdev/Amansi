import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../l10n/generated/app_localizations.dart';

typedef ProfilePhotoPicker = Future<String?> Function(BuildContext context);

Future<String?> _pickFromDevice(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final source = await showAmansiChoiceSheet<ImageSource>(
    context: context,
    title: l10n.profilePhotoChangeAction,
    cancelLabel: l10n.cancelAction,
    choices: [
      AmansiChoice(value: ImageSource.camera, label: l10n.photoFromCamera),
      AmansiChoice(value: ImageSource.gallery, label: l10n.photoFromGallery),
    ],
  );
  if (source == null) return null;
  final image = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 85);
  return image?.path;
}

final profilePhotoPickerProvider = Provider<ProfilePhotoPicker>((ref) => _pickFromDevice);
