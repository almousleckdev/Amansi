import 'package:amansi_network/amansi_network.dart';

import 'vendor_account.dart';
import 'vendor_account_repository.dart';

class ApiVendorAccountRepository implements VendorAccountRepository {
  const ApiVendorAccountRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/staff/me';

  final ApiClient _client;

  @override
  Future<VendorAccount> fetch() async {
    final response = await _client.get(_root);
    return VendorAccount.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword) =>
      _client.post('$_root/password', data: {'currentPassword': currentPassword, 'newPassword': newPassword});

  @override
  Future<void> deleteAccount(String password) => _client.post('$_root/delete', data: {'password': password});
}
