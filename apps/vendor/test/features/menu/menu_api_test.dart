import 'dart:io';

import 'package:amansi_network/testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/menu/data/api_menu_repository.dart';
import 'package:vendor_app/features/menu/data/dish.dart';
import 'package:vendor_app/features/menu/data/dish_details.dart';

import '../../support/test_menu.dart';

const _root = '/api/v1/vendor/catalog/products';

const _json = {
  'id': 'd1',
  'categoryId': 'meals',
  'name': 'Yassa',
  'description': null,
  'basePrice': {'amountMinorUnits': 3000, 'currency': 'XOF'},
  'images': [
    {'id': 'p1', 'url': 'https://photos.example/1.jpg'},
  ],
  'status': 'INACTIVE',
  'optionGroups': [
    {
      'id': 'g1',
      'name': 'Accompagnement',
      'required': false,
      'minSelections': 0,
      'maxSelections': 2,
      'displayOrder': 3,
      'options': [
        {
          'id': 'o1',
          'name': 'Riz',
          'priceDelta': {'amountMinorUnits': 250, 'currency': 'XOF'},
          'displayOrder': 0,
        },
      ],
    },
  ],
};

void main() {
  late RecordingHttpAdapter server;
  late ApiMenuRepository menu;

  setUp(() {
    server = RecordingHttpAdapter();
    menu = ApiMenuRepository(server.client);
  });

  List<String> calls() => [for (final request in server.requests) '${request.method} ${request.path}'];

  test('reads a dish with its photos and options', () {
    final dish = Dish.fromJson(_json);

    expect(dish.available, isFalse);
    expect(dish.price, cfa(3000));
    expect(dish.photos.single.id, 'p1');
    expect(dish.choices.single.allowsSeveral, isTrue);
    expect(dish.choices.single.displayOrder, 3);
    expect(dish.choices.single.options.single.extraPrice, cfa(250));
  });

  test('loads the dishes, the sections and the categories', () async {
    server.nextResponse = const <dynamic>[];

    expect((await menu.fetch()).dishes, isEmpty);
    expect(
      calls(),
      unorderedEquals(['GET $_root', 'GET /api/v1/vendor/catalog/menu-groups', 'GET /api/v1/product-categories']),
    );
  });

  test('sold out and available call the dish', () async {
    await menu.setAvailable('d1', available: false);
    await menu.setAvailable('d1', available: true);

    expect(calls(), ['POST $_root/d1/deactivate', 'POST $_root/d1/activate']);
  });

  test('a new dish is sent whole', () async {
    server.nextResponse = _json;
    final details = Dish.fromJson(_json).details;

    expect((await menu.create(details)).id, 'd1');
    expect(calls(), ['POST $_root']);
    expect(server.body, {
      'categoryId': 'meals',
      'name': 'Yassa',
      'description': null,
      'basePrice': {'amountMinorUnits': 3000, 'currency': 'XOF'},
    });
  });

  test('an edit sends only what changed', () async {
    final dish = testDish('Yassa');
    await menu.update(dish, dish.details);
    expect(server.requests, isEmpty);

    await menu.update(dish, DishDetails(name: 'Yassa', description: 'Citron', price: cfa(3500), categoryId: 'meals'));
    expect(calls(), ['PUT $_root/yassa/description', 'PUT $_root/yassa/price']);
    expect(server.body, {
      'price': {'amountMinorUnits': 3500, 'currency': 'XOF'},
    });
  });

  test('a photo is sent as an image the server accepts', () async {
    server.nextResponse = {'id': 'p2', 'url': 'https://photos.example/2.jpg'};
    final folder = Directory.systemTemp.createTempSync('menu');
    addTearDown(() => folder.deleteSync(recursive: true));
    for (final (name, type) in [('a.jpg', 'image/jpeg'), ('b.png', 'image/png'), ('c.webp', 'image/webp')]) {
      final file = File('${folder.path}/$name')..writeAsBytesSync([1]);
      await menu.addPhoto('d1', file.path);
      final sent = (server.body! as FormData).files.single;
      expect((sent.key, sent.value.contentType.toString()), ('image', type));
    }
  });

  test('an option is created without an id and replaced with one', () async {
    await menu.saveChoice('d1', testChoice(id: null, displayOrder: 4));
    await menu.saveChoice('d1', testChoice(id: 'g1'));
    await menu.removeChoice('d1', 'g1');

    expect(calls(), [
      'POST $_root/d1/option-groups',
      'PUT $_root/d1/option-groups/g1',
      'DELETE $_root/d1/option-groups/g1',
    ]);
    final body = server.requests.first.body! as Map<String, dynamic>;
    expect((body['required'], body['minSelections'], body['maxSelections'], body['displayOrder']), (true, 1, 1, 4));
    expect((body['options'] as List).last, {
      'name': 'Alloco',
      'priceDelta': {'amountMinorUnits': 0, 'currency': 'XOF'},
      'displayOrder': 1,
    });
  });
}
