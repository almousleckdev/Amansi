import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/api_vendor_account_repository.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/sign_in/data/api_vendor_auth_repository.dart';

void main() {
  late RecordingHttpAdapter server;

  setUp(() => server = RecordingHttpAdapter());

  test('a linked account answers with its session', () async {
    server.nextResponse = {'linkedToBusiness': true, 'accessToken': 'a', 'refreshToken': 'r'};

    final answer = await ApiVendorAuthRepository(server.client).verifyCode('+22370000001', '1234');

    expect(answer.tokens!.accessToken, 'a');
    expect(server.requests.single.path, '/api/v1/vendor/auth/otp/verify');
    expect(server.requests.single.body, {'phoneNumber': '+22370000001', 'code': '1234', 'device': 'PHONE'});
  });

  test('an account without a restaurant has no session', () async {
    server.nextResponse = {'linkedToBusiness': false, 'onboardingToken': 'o', 'staffAccountId': 'id'};

    final answer = await ApiVendorAuthRepository(server.client).signInWithPassword('+22370000001', 'secret-pass');

    expect(answer.tokens, isNull);
    expect(answer.onboardingToken, 'o');
    expect(server.requests.single.path, '/api/v1/vendor/auth/password/login');
    expect(server.requests.single.body, {'phoneNumber': '+22370000001', 'password': 'secret-pass', 'device': 'PHONE'});
  });

  test('an account without a restaurant is deleted with its limited access', () async {
    server.nextResponse = null;

    await ApiVendorAuthRepository(server.client).deleteAccount('limited');

    expect(server.requests.single.path, '/api/v1/vendor/auth/account/delete');
    expect(server.requests.single.body, isEmpty);
    expect(server.headers!['Authorization'], 'Bearer limited');
  });

  test('the account carries the state of the restaurant', () async {
    server.nextResponse = {
      'staffAccountId': 'awa',
      'role': 'OWNER',
      'businessDisplayName': 'Chez Awa',
      'businessLogoUrl': 'https://photos.example/logo.jpg',
      'businessStatus': 'REJECTED',
      'businessRejectionReason': 'Pièce illisible',
      'businessCanResubmit': true,
      'businessStatusReason': null,
      'mustChangePassword': false,
      'permissions': ['ORDER_UPDATE', 'A_LATER_PERMISSION'],
    };

    final account = await ApiVendorAccountRepository(server.client).fetch();

    expect((account.staffId, account.logoUrl), ('awa', 'https://photos.example/logo.jpg'));
    expect(account.status, BusinessStatus.rejected);
    expect(account.rejectionReason, 'Pièce illisible');
    expect(account.canResubmit, isTrue);
    expect(account.isOwner, isTrue);
    expect(account.can(VendorPermission.orderUpdate), isTrue);
    expect(server.requests.single.path, '/api/v1/vendor/staff/me');
  });

  test('deleting the account sends the password', () async {
    await ApiVendorAccountRepository(server.client).deleteAccount('mon-secret');

    expect(server.requests.single.path, '/api/v1/vendor/staff/me/delete');
    expect(server.requests.single.body, {'password': 'mon-secret'});
  });

  test('every state of the backend is known', () {
    for (final name in ['PENDING_REVIEW', 'REJECTED', 'ACTIVE', 'SUSPENDED', 'DEACTIVATED', 'DELETED']) {
      expect(BusinessStatus.fromApi(name).apiName, name);
    }
    expect(() => BusinessStatus.fromApi('UNKNOWN'), throwsFormatException);
  });

  test('the app signs in as a restaurant', () => expect(ApiActor.vendor.apiRoot, '/api/v1/vendor'));
}
