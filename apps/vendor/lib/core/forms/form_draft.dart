import 'package:flutter/foundation.dart';

abstract class FormDraft extends ChangeNotifier {
  String? _savedContent;

  List<Object?> get content;

  bool get isComplete;

  String get _currentContent => content.join('\u0000');

  bool get hasChanges => _savedContent != _currentContent;

  void markSaved() {
    _savedContent = _currentContent;
    notifyListeners();
  }
}
