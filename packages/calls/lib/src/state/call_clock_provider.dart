import 'package:flutter_riverpod/flutter_riverpod.dart';

final callClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
