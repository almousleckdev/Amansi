import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'alert_presenter.dart';
import 'local_alert_presenter.dart';

final alertPresenterProvider = Provider<AlertPresenter>((ref) => LocalAlertPresenter());
