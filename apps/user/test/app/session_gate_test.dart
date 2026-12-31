import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/app/app_shell.dart';
import 'package:user_app/app/session_gate.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';

void main() {
  testWidgets('no page opens before the app knows whether someone is signed in', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [hasStoredSessionProvider.overrideWith((ref) => Completer<bool>().future)],
        child: const Directionality(textDirection: TextDirection.ltr, child: SessionGate()),
      ),
    );
    await tester.pump(const Duration(seconds: 5));

    expect(find.byType(AppShell), findsNothing);
  });
}
