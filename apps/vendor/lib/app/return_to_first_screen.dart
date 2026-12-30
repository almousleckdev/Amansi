import 'package:flutter/widgets.dart';

void returnToFirstScreen(BuildContext context) => Navigator.of(context).popUntil((route) => route.isFirst);
