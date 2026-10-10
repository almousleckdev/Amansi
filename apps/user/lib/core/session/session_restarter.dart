import 'package:flutter/foundation.dart';

class SessionRestarter extends ChangeNotifier {
  int _generation = 0;

  int get generation => _generation;

  void restart() {
    _generation++;
    notifyListeners();
  }
}
