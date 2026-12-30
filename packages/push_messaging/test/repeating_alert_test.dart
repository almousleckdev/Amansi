import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const every = Duration(seconds: 27);
  final noon = DateTime(2026, 12, 29, 12);
  late DateTime now;
  late FakeAlertPresenter presenter;
  late RepeatingAlert alert;

  setUp(() {
    now = noon;
    presenter = FakeAlertPresenter();
    alert = RepeatingAlert(presenter: presenter, now: () => now);
  });

  void start({bool Function()? isAnswered}) => alert.start(
    until: noon.add(const Duration(minutes: 1)),
    every: every,
    alertFor: (left) => PushTap(type: 'NEW_ORDER', title: 'Nouvelle commande', ringFor: left),
    isAnswered: isAnswered,
  );

  Future<void> pass(WidgetTester tester, Duration duration) async {
    now = now.add(duration);
    await tester.pump(duration);
  }

  testWidgets('it rings at once, then again each time the sound has ended, for the time left', (tester) async {
    start();
    await pass(tester, every);
    await pass(tester, every);

    expect(presenter.shown.map((alert) => alert.ringFor.inSeconds), [60, 33, 6]);
    alert.stop();
  });

  testWidgets('it ends by itself when the time is over', (tester) async {
    start();
    await pass(tester, const Duration(minutes: 2));
    await pass(tester, const Duration(minutes: 2));

    expect(presenter.shown, hasLength(1));
    expect(presenter.stops, 1);
    expect(alert.isRunning, isFalse);
  });

  testWidgets('stopping silences the phone once and nothing rings later', (tester) async {
    start();
    alert.stop();
    alert.stop();
    await pass(tester, every);

    expect(presenter.shown, hasLength(1));
    expect(presenter.stops, 1);
  });

  testWidgets('an alert answered in the meantime is not raised again', (tester) async {
    var answered = false;
    start(isAnswered: () => answered);
    answered = true;
    await pass(tester, every);

    expect(presenter.shown, hasLength(1));
    expect(alert.isRunning, isFalse);
  });
}
