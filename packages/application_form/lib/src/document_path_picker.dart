import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import 'document_source.dart';
import 'strings/application_form_strings.dart';

class DocumentPathPicker {
  const DocumentPathPicker();

  static const _longestSide = 2400.0;
  static const _quality = 85;
  static const _pdf = XTypeGroup(
    label: 'PDF',
    extensions: ['pdf'],
    mimeTypes: ['application/pdf'],
    uniformTypeIdentifiers: ['com.adobe.pdf'],
  );

  Future<String?> pick(BuildContext context, {bool allowPdf = true}) async {
    final strings = ApplicationFormStrings.of(context);
    final source = await showAmansiChoiceSheet(
      context: context,
      title: strings.sourceTitle,
      cancelLabel: strings.cancel,
      choices: [
        AmansiChoice(value: DocumentSource.camera, label: strings.takePhoto),
        AmansiChoice(value: DocumentSource.gallery, label: strings.chooseFromGallery),
        if (allowPdf) AmansiChoice(value: DocumentSource.pdf, label: strings.choosePdf),
      ],
    );
    return switch (source) {
      null => null,
      DocumentSource.pdf => (await openFile(acceptedTypeGroups: const [_pdf]))?.path,
      DocumentSource.camera => _photo(ImageSource.camera),
      DocumentSource.gallery => _photo(ImageSource.gallery),
    };
  }

  Future<List<String>> pickPhotos(BuildContext context, {required int limit}) async {
    final strings = ApplicationFormStrings.of(context);
    final source = await showAmansiChoiceSheet(
      context: context,
      title: strings.sourceTitle,
      cancelLabel: strings.cancel,
      choices: [
        AmansiChoice(value: ImageSource.camera, label: strings.takePhoto),
        AmansiChoice(value: ImageSource.gallery, label: strings.chooseFromGallery),
      ],
    );
    if (source == null) return const [];
    if (source == ImageSource.gallery && limit > 1) return _gallery(limit);
    final path = await _photo(source);
    return [?path];
  }

  Future<List<String>> _gallery(int limit) async {
    final photos = await ImagePicker().pickMultiImage(
      maxWidth: _longestSide,
      maxHeight: _longestSide,
      imageQuality: _quality,
      limit: limit,
    );
    return [for (final photo in photos.take(limit)) photo.path];
  }

  Future<String?> _photo(ImageSource source) async {
    final photo = await ImagePicker().pickImage(
      source: source,
      maxWidth: _longestSide,
      maxHeight: _longestSide,
      imageQuality: _quality,
    );
    return photo?.path;
  }
}
