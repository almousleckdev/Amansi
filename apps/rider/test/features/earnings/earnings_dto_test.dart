import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/earnings/data/api_earnings_repository.dart';
import 'package:rider_app/features/earnings/data/earnings_period.dart';
import 'package:rider_app/features/earnings/data/earnings_summary_dto.dart';
import 'package:rider_app/features/earnings/data/transaction_dto.dart';
import 'package:rider_app/features/earnings/data/transaction_kind.dart';
import 'package:rider_app/features/earnings/data/transaction_page_dto.dart';
import 'package:rider_app/features/earnings/data/withdrawal_status.dart';
import 'package:rider_app/features/notifications/data/api_notifications_repository.dart';
import 'package:rider_app/features/notifications/data/notification_dto.dart';
import 'package:rider_app/features/notifications/data/notification_type.dart';
import 'package:rider_app/features/profile/data/api_profile_repository.dart';
import 'package:rider_app/features/profile/data/driver_me_dto.dart';
import 'package:rider_app/features/support/data/api_support_repository.dart';
import 'package:rider_app/features/support/data/support_category.dart';

import '../../support/dispatch_json.dart';

void main() {
  late RecordingHttpAdapter adapter;

  setUp(() => adapter = RecordingHttpAdapter());

  group('earnings', () {
    test('reads the summary of a period', () async {
      adapter.nextResponse = earningsSummaryJson();

      final summary = await ApiEarningsRepository(adapter.client).summary(EarningsPeriod.week);

      expect(adapter.path, '/api/v1/driver/earnings/summary');
      expect(adapter.queryParameters, {'period': 'WEEK'});
      expect(summary.earning.amountMinorUnits, 7500);
      expect(summary.available.amountMinorUnits, 12350);
      expect(summary.pending.amountMinorUnits, 3850);
      expect(summary.minimumWithdrawal.amountMinorUnits, 1000);
    });

    test('reads a page of transactions', () async {
      adapter.nextResponse = transactionPageJson(
        [transactionJson(), transactionJson(kind: 'WITHDRAWAL', status: 'PAID')],
        size: 1,
        total: 5,
      );

      final page = await ApiEarningsRepository(adapter.client).transactions(page: 2, size: 1);

      expect(adapter.queryParameters, {'page': 2, 'size': 1});
      expect(page.items.first.isCredit, isTrue);
      expect(page.items.last.kind, TransactionKind.withdrawal);
      expect(page.items.last.withdrawalStatus, WithdrawalStatus.paid);
      expect(page.hasMore, isTrue);
    });

    test('requests a withdrawal', () async {
      adapter.nextResponse = {};

      await ApiEarningsRepository(adapter.client).requestWithdrawal(5000, requestId: 'request-1');

      expect(adapter.method, 'POST');
      expect(adapter.path, '/api/v1/driver/withdrawals');
      expect(adapter.body, {'amountMinorUnits': 5000, 'requestId': 'request-1'});
    });

    test('reads, saves and finds no payout account', () async {
      final repository = ApiEarningsRepository(adapter.client);
      adapter
        ..statusCode = 204
        ..nextResponse = null;
      expect(await repository.payoutAccount(), isNull);

      adapter
        ..statusCode = 200
        ..nextResponse = payoutAccountJson();
      expect((await repository.payoutAccount())!.accountReference, 'moussa.diarra@email.com');

      await repository.sendPayoutAccountCode();
      expect(adapter.method, 'POST');
      expect(adapter.path, '/api/v1/driver/payout-account/code');

      await repository.savePayoutAccount('a@b.c', '1234');
      expect(adapter.method, 'PUT');
      expect(adapter.path, '/api/v1/driver/payout-account');
      expect(adapter.body, {'accountReference': 'a@b.c', 'verificationCode': '1234'});
    });

    test('knows the last page and credits versus debits', () {
      final last = TransactionPageDto.fromJson(transactionPageJson([transactionJson()], page: 1, size: 1, total: 2));

      expect(last.hasMore, isFalse);
      expect(TransactionDto.fromJson(transactionJson(kind: 'WITHDRAWAL')).isCredit, isFalse);
      expect(EarningsSummaryDto.fromJson(earningsSummaryJson(deliveries: 9)).deliveries, 9);
    });
  });

  group('notifications', () {
    test('reads a page, the unread count and marks everything read', () async {
      final repository = ApiNotificationsRepository(adapter.client);

      adapter.nextResponse = notificationPageJson([notificationJson()]);
      final page = await repository.page(page: 1, size: 5);
      expect(adapter.path, '/api/v1/driver/notifications');
      expect(adapter.queryParameters, {'page': 1, 'size': 5});
      expect(page.items.single.type, NotificationType.newDeliveryOffer);
      expect(page.items.single.params['pickupName'], 'Le Jardin');

      adapter.nextResponse = {'unread': 4};
      expect(await repository.unreadCount(), 4);
      expect(adapter.path, '/api/v1/driver/notifications/unread-count');

      adapter.nextResponse = null;
      await repository.markAllRead();
      expect(adapter.method, 'POST');
      expect(adapter.path, '/api/v1/driver/notifications/read-all');
    });

    test('an unknown type does not break the list', () {
      final notification = NotificationDto.fromJson(notificationJson(type: 'SOMETHING_NEW'), NotificationType.tryParse);

      expect(notification.type, isNull);
      expect(NotificationType.tryParse('EARNING_ADDED'), NotificationType.earningAdded);
      expect(NotificationType.tryParse('TIP_RECEIVED'), NotificationType.tipReceived);
    });
  });

  test('reads the driver profile', () async {
    adapter.nextResponse = driverMeJson();

    final profile = await ApiProfileRepository(adapter.client).me();

    expect(adapter.path, '/api/v1/driver/me');
    expect(profile.fullName, 'Moussa Diarra');
    expect(profile.isApproved, isTrue);
    expect(profile.isOnline, isTrue);
    expect(DriverMeDto.fromJson(driverMeJson(availability: 'OFFLINE')).isOnline, isFalse);
  });

  group('support', () {
    test('reads the contacts', () async {
      adapter.nextResponse = {'supportPhone': '+22370000100', 'emergencyPhone': null};

      final contacts = await ApiSupportRepository(adapter.client).contacts();

      expect(adapter.path, '/api/v1/driver/support/contacts');
      expect(contacts.supportPhone, '+22370000100');
      expect(contacts.emergencyPhone, isNull);
    });

    test('sends a report with or without a delivery', () async {
      final repository = ApiSupportRepository(adapter.client);
      adapter.nextResponse = {};

      await repository.report(category: SupportCategory.accident, message: 'Chute');
      expect(adapter.path, '/api/v1/driver/support/requests');
      expect(adapter.body, {'category': 'ACCIDENT', 'message': 'Chute'});

      await repository.report(category: SupportCategory.other, message: 'Aide', deliveryId: 'd-1');
      expect(adapter.body, {'category': 'OTHER', 'message': 'Aide', 'deliveryId': 'd-1'});
    });
  });
}
