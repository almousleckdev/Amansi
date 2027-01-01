import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/bookings/presentation/screens/booking_list_screen.dart';
import 'package:vendor_app/features/bookings/presentation/screens/bookings_screen.dart';
import 'package:vendor_app/features/notifications/data/notification_type.dart';
import 'package:vendor_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:vendor_app/features/reviews/presentation/screens/reviews_screen.dart';

import '../support/test_bookings.dart';
import '../support/test_orders.dart';
import '../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tapAlert(WidgetTester tester, String type) async {
    app.push.tapController.add(PushTap(type: type));
    await tester.pumpAndSettle();
  }

  testWidgets('a booking alert opens the requests', (tester) async {
    app.bookings.bookings = [testBooking('b1')];
    await app.open(tester);
    await tapAlert(tester, 'NEW_BOOKING_REQUEST');

    expect(find.byType(BookingListScreen), findsOneWidget);
    expect(find.text('4 personnes · Anniversaire'), findsOneWidget);
    await tester.tap(find.byType(AmansiBackButton));
    await tester.pumpAndSettle();
    expect(find.text('Mon restaurant'), findsOneWidget);
  });

  testWidgets('a request that still waits opens the requests', (tester) async {
    app.bookings.bookings = [testBooking('b1')];
    await app.open(tester);
    await tapAlert(tester, 'BOOKING_STILL_WAITING');

    expect(find.byType(BookingListScreen), findsOneWidget);
    expect(find.text('4 personnes · Anniversaire'), findsOneWidget);
  });

  testWidgets('a reminder about the day opens the day', (tester) async {
    await app.open(tester);
    await tapAlert(tester, 'BOOKING_DAY_SUMMARY');

    expect(find.byType(BookingsScreen), findsOneWidget);
  });

  testWidgets('a cancelled booking alert opens the history', (tester) async {
    app.bookings.bookings = [testBooking('b1', status: BookingStatus.cancelled, reason: 'Un imprévu')];
    await app.open(tester);
    await tapAlert(tester, 'BOOKING_CANCELLED_BY_CUSTOMER');

    expect(find.text('Motif : Un imprévu'), findsOneWidget);
  });

  testWidgets('a review alert opens the reviews', (tester) async {
    await app.open(tester);
    await tapAlert(tester, 'REVIEW_RECEIVED');

    expect(find.byType(ReviewsScreen), findsOneWidget);
  });

  testWidgets('someone without the right gets the notifications instead', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'fanta',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
    );
    await app.open(tester);
    await tapAlert(tester, 'REVIEW_RECEIVED');

    expect(find.byType(ReviewsScreen), findsNothing);
    expect(find.byType(NotificationsScreen), findsOneWidget);
  });

  testWidgets('the notification list opens the same screens', (tester) async {
    app.notifications.items = [
      InboxNotification(
        id: 'n',
        type: NotificationType.reviewReceived,
        params: const {'rating': '4'},
        createdAt: noon,
        read: false,
      ),
    ];
    await app.open(tester);
    await tester.tap(find.byType(AmansiNotificationBell));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvel avis'));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewsScreen), findsOneWidget);
  });
}
