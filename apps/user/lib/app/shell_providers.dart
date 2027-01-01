import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ShellTab { home, explore, orders, profile }

final shellTabProvider = StateProvider<ShellTab>((ref) => ShellTab.home);

final exploreOffersRequestProvider = StateProvider<int>((ref) => 0);

final exploreBookingRequestProvider = StateProvider<int>((ref) => 0);

final exploreSearchRequestProvider = StateProvider<int>((ref) => 0);
