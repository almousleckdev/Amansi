import 'package:flutter/widgets.dart';

class ApplicationProblemSpot extends StatelessWidget {
  const ApplicationProblemSpot({super.key, required this.present, required this.child});

  final bool present;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
