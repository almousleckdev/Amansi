import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/features/addresses/data/recipient_gender.dart';
import 'package:user_app/features/addresses/data/address_dto.dart';
import 'package:user_app/features/addresses/data/address_repository.dart';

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

Map<String, dynamic> _address({bool isDefault = false}) => {
      'id': 'addr-1',
      'label': 'Home',
      'latitude': 12.6392,
      'longitude': -8.0029,
      'landmark': 'blue gate near Total station',
      'deliveryNote': null,
      'recipientName': 'Awa Traore',
      'recipientPhone': '+22370000000',
      'street': null,
      'neighborhood': null,
      'city': null,
      'buildingDetails': null,
      'isDefault': isDefault,
      'createdAt': '2026-09-27T12:00:00Z',
      'updatedAt': '2026-09-27T12:00:00Z',
    };

void main() {
  test('list GETs the addresses endpoint and maps every address', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = {'items': null}
      ..nextStatusCode = 200;
    adapter.nextResponse = <String, dynamic>{};
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = AddressRepository(client);

    adapter.nextResponse = <String, dynamic>{};
    final overridden = _RecordingAdapterList([_address(isDefault: true), _address()]);
    client.dio.httpClientAdapter = overridden;

    final addresses = await repository.list();

    expect(overridden.method, 'GET');
    expect(overridden.path, '/api/v1/customer/addresses');
    expect(addresses, hasLength(2));
    expect(addresses.first.label, 'Home');
    expect(addresses.first.recipientPhone, '+22370000000');
    expect(addresses.first.isDefault, isTrue);
  });

  test('create POSTs every field and returns the mapped address', () async {
    final adapter = _RecordingAdapter()..nextResponse = _address();
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = AddressRepository(client);

    final result = await repository.create(
      label: 'Home',
      latitude: 12.6392,
      longitude: -8.0029,
      landmark: 'blue gate near Total station',
      recipientName: 'Awa Traore',
      recipientPhone: '+22370000000',
    );

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/addresses');
    final body = adapter.data as Map<String, dynamic>;
    expect(body['label'], 'Home');
    expect(body['recipientName'], 'Awa Traore');
    expect(body.containsKey('deliveryNote'), isFalse);
    expect(body.containsKey('recipientGender'), isFalse);
    expect(result.id, 'addr-1');
    expect(result.recipientGender, isNull);
  });

  test('create sends the recipient title and the response brings it back', () async {
    final adapter = _RecordingAdapter()..nextResponse = {..._address(), 'recipientGender': 'FEMALE'};
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;

    final result = await AddressRepository(client).create(
      label: 'Home',
      latitude: 12.6392,
      longitude: -8.0029,
      landmark: 'blue gate near Total station',
      recipientName: 'Awa Traore',
      recipientPhone: '+22370000000',
      recipientGender: RecipientGender.female,
    );

    expect((adapter.data as Map<String, dynamic>)['recipientGender'], 'FEMALE');
    expect(result.recipientGender, RecipientGender.female);
  });

  test('the full address joins the parts that were given', () {
    final dto = AddressDto.fromJson({..._address(), 'street': ' Rue 12 ', 'city': 'Bamako', 'neighborhood': '  '});

    expect(dto.fullAddress, 'blue gate near Total station, Rue 12, Bamako');
  });

  test('the short address leads with the street and falls back to the landmark and label', () {
    final withStreet = AddressDto.fromJson({..._address(), 'street': ' Rue 12 ', 'city': 'Bamako'});
    final landmarkOnly = AddressDto.fromJson(_address());
    final blank = AddressDto.fromJson({..._address(), 'landmark': '  '});

    expect(withStreet.shortAddress, 'Rue 12');
    expect(landmarkOnly.shortAddress, 'blue gate near Total station');
    expect(blank.shortAddress, blank.label);
  });

  test('update PUTs to the address id path', () async {
    final adapter = _RecordingAdapter()..nextResponse = _address();
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = AddressRepository(client);

    await repository.update(
      addressId: 'addr-1',
      label: 'Home',
      latitude: 12.6392,
      longitude: -8.0029,
      landmark: 'blue gate near Total station',
      recipientName: 'Awa Traore',
      recipientPhone: '+22370000000',
    );

    expect(adapter.method, 'PUT');
    expect(adapter.path, '/api/v1/customer/addresses/addr-1');
  });

  test('makeDefault POSTs to the default sub-path', () async {
    final adapter = _RecordingAdapter()..nextResponse = _address(isDefault: true);
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = AddressRepository(client);

    final result = await repository.makeDefault('addr-1');

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/addresses/addr-1/default');
    expect(result.isDefault, isTrue);
  });

  test('delete DELETEs the address id path', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = const {}
      ..nextStatusCode = 204;
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = AddressRepository(client);

    await repository.delete('addr-1');

    expect(adapter.method, 'DELETE');
    expect(adapter.path, '/api/v1/customer/addresses/addr-1');
  });
}

class _RecordingAdapterList implements HttpClientAdapter {
  _RecordingAdapterList(this.items);

  final List<Map<String, dynamic>> items;
  String? method;
  String? path;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.path;
    return ResponseBody.fromString(
      jsonEncode(items),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
