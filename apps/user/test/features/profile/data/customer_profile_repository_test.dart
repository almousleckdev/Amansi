import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/features/profile/data/customer_profile_repository.dart';

class _RecordingAdapter implements HttpClientAdapter {
  String? method;
  String? path;
  Object? data;
  Map<String, dynamic> nextResponse = const {};
  int nextStatusCode = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.path;
    data = options.data;
    return ResponseBody.fromString(
      jsonEncode(nextResponse),
      nextStatusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('getProfile GETs the current profile', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = {
        'id': 'u1',
        'phoneNumber': '+22370000000',
        'name': 'Aïcha',
        'email': 'a@x.com',
        'avatarUrl': 'https://x/avatar.png',
      };
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = CustomerProfileRepository(client);

    final result = await repository.getProfile();

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/account/profile');
    expect(result.phoneNumber, '+22370000000');
    expect(result.name, 'Aïcha');
    expect(result.email, 'a@x.com');
    expect(result.avatarUrl, 'https://x/avatar.png');
  });

  test('updateProfile PUTs name and email and returns the updated profile', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = {
        'id': 'u1',
        'phoneNumber': '+22370000000',
        'name': 'Aïcha',
        'email': 'a@x.com',
        'avatarUrl': null,
      };
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = CustomerProfileRepository(client);

    final result = await repository.updateProfile(name: 'Aïcha', email: 'a@x.com');

    expect(adapter.method, 'PUT');
    expect(adapter.path, '/api/v1/customer/account/profile');
    final body = adapter.data as Map<String, dynamic>;
    expect(body['name'], 'Aïcha');
    expect(body['email'], 'a@x.com');
    expect(result.name, 'Aïcha');
    expect(result.email, 'a@x.com');
  });

  test('updateProfile omits fields that were not provided', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = {'id': 'u1', 'phoneNumber': '+22370000000', 'name': null, 'email': null, 'avatarUrl': null};
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = CustomerProfileRepository(client);

    await repository.updateProfile(name: 'Aïcha');

    final body = adapter.data as Map<String, dynamic>;
    expect(body.containsKey('email'), isFalse);
  });

  test('deleteAccount POSTs to the delete endpoint', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = const {}
      ..nextStatusCode = 204;
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = CustomerProfileRepository(client);

    await repository.deleteAccount(password: 'Secret123!');

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/account/delete');
    expect((adapter.data as Map<String, dynamic>)['password'], 'Secret123!');
  });
}
