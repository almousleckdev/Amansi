import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, Widget child) =>
    MaterialApp(theme: ThemeData(platform: platform), home: Scaffold(body: child));

void main() {
  testWidgets('the phone field uses a Cupertino input and a Cupertino chevron on iOS', (tester) async {
    await tester.pumpWidget(
      _harness(TargetPlatform.iOS, PhoneNumberField(controller: TextEditingController(), placeholder: '70 00 00 00')),
    );

    expect(find.byType(CupertinoTextField), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byIcon(CupertinoIcons.chevron_right), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.text('+223'), findsOneWidget);
  });

  testWidgets('the phone field uses a Material input and a Material chevron on Android', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.android,
        PhoneNumberField(controller: TextEditingController(), placeholder: '70 00 00 00'),
      ),
    );

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(CupertinoTextField), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.chevron_right), findsNothing);
  });

  testWidgets('the password field uses Cupertino icons and input on iOS', (tester) async {
    final controller = TextEditingController(text: 'secret');
    await tester.pumpWidget(_harness(TargetPlatform.iOS, PasswordField(controller: controller, placeholder: 'Password')));

    expect(find.byType(CupertinoTextField), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.eye_slash), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.xmark), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNothing);
    expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);
  });

  testWidgets('the password field uses Material icons and input on Android', (tester) async {
    final controller = TextEditingController(text: 'secret');
    await tester.pumpWidget(
      _harness(TargetPlatform.android, PasswordField(controller: controller, placeholder: 'Password')),
    );

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.eye_slash), findsNothing);
  });

  testWidgets('the password can be revealed, hidden again and cleared', (tester) async {
    final controller = TextEditingController(text: 'secret');
    await tester.pumpWidget(
      _harness(TargetPlatform.android, PasswordField(controller: controller, placeholder: 'Password')),
    );
    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();
    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, isFalse);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(controller.text, isEmpty);
  });

  testWidgets('the search bar uses a Cupertino input and search icon on iOS', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, const AmansiSearchBar(hintText: 'Search')));

    expect(find.byType(CupertinoTextField), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.search), findsOneWidget);
    expect(find.byIcon(Icons.search), findsNothing);
  });

  testWidgets('the labelled text field shows its label above a platform input', (tester) async {
    await tester.pumpWidget(
      _harness(TargetPlatform.iOS, const AmansiTextField(label: 'Landmark', hintText: 'Near the market')),
    );

    expect(find.text('Landmark'), findsOneWidget);
    expect(find.byType(CupertinoTextField), findsOneWidget);
  });
}
