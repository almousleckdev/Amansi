import 'dart:io';

import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/widgets.dart';

class FakeDocumentPicker extends DocumentPathPicker {
  FakeDocumentPicker(this._folder);

  final Directory _folder;
  int bytes = 4;
  final List<bool> pdfAllowed = [];
  final List<int> photoLimits = [];
  int photosPicked = 1;

  @override
  Future<List<String>> pickPhotos(BuildContext context, {required int limit}) async {
    photoLimits.add(limit);
    return [for (var photo = 1; photo <= photosPicked; photo++) '${_folder.path}/${photoLimits.length}-$photo.jpg'];
  }

  @override
  Future<String?> pick(BuildContext context, {bool allowPdf = true}) async {
    pdfAllowed.add(allowPdf);
    final file = File('${_folder.path}/${pdfAllowed.length}.pdf')..openSync(mode: FileMode.write).truncateSync(bytes);
    return file.path;
  }
}
