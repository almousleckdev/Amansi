import 'package:flutter/widgets.dart';

bool amansiCanGoBack(BuildContext context) => ModalRoute.of(context)?.canPop ?? false;
