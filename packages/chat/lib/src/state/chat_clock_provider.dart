import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
