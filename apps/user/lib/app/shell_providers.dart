import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ShellTab { home, explore, orders, profile }

final shellTabProvider = StateProvider<ShellTab>((ref) => ShellTab.home);

final exploreSearchRequestProvider = StateProvider<int>((ref) => 0);
