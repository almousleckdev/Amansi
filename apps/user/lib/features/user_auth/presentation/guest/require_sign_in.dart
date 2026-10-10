import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/session_provider.dart';
import '../screens/phone_entry_screen.dart';
import 'auth_entry_route.dart';

Future<bool> requireSignIn(BuildContext context, WidgetRef ref) async {
  if (ref.read(isSignedInProvider)) return true;
  final signedIn = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      settings: const RouteSettings(name: authEntryRouteName),
      fullscreenDialog: true,
      builder: (_) => const PhoneEntryScreen(),
    ),
  );
  return signedIn ?? false;
}
