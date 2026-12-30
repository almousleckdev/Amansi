import 'package:flutter/widgets.dart';

class ApplicationFormAttempts extends InheritedWidget {
  const ApplicationFormAttempts({super.key, required this.count, required super.child});

  final int count;

  static int of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ApplicationFormAttempts>()?.count ?? 0;

  @override
  bool updateShouldNotify(ApplicationFormAttempts oldWidget) => oldWidget.count != count;
}
