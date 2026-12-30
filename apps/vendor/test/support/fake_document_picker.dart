import 'dart:io';

import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/widgets.dart';

class FakeDocumentPicker extends DocumentPathPicker {
  FakeDocumentPicker(this._folder);

  final Directory _folder;
  int bytes = 4;
  final List<bool> pdfAllowed = [];

  @override
  Future<String?> pick(BuildContext context, {bool allowPdf = true}) async {
    pdfAllowed.add(allowPdf);
    final file = File('${_folder.path}/${pdfAllowed.length}.pdf')..openSync(mode: FileMode.write).truncateSync(bytes);
    return file.path;
  }
}
