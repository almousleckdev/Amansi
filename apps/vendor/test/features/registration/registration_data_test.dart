import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'dart:io';

import 'package:amansi_network/testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/registration/data/api_registration_repository.dart';
import 'package:vendor_app/features/registration/data/business_category.dart';
import 'package:vendor_app/features/registration/data/business_type.dart';
import 'package:vendor_app/features/restaurant/data/new_location.dart';
import 'package:vendor_app/features/restaurant/data/opening_day.dart';
import 'package:vendor_app/features/restaurant/data/restaurant_address.dart';
import 'package:vendor_app/features/registration/data/owner_id_type.dart';
import 'package:vendor_app/features/registration/data/registration_document.dart';
import 'package:vendor_app/features/registration/data/restaurant_application.dart';
import 'package:vendor_app/features/registration/presentation/registration_draft.dart';

import '../../support/fake_registration_repository.dart';

const _location = NewLocation(
  address: RestaurantAddress(
    name: 'Badalabougou',
    address: 'Rue 12',
    city: 'Bamako',
    province: 'Bamako',
    latitude: 12.61,
    longitude: -7.97,
  ),
  openingDays: [
    OpeningDay(weekday: DateTime.monday, closesAt: 90),
    OpeningDay(weekday: DateTime.sunday, isOpen: false),
  ],
);

void main() {
  late RecordingHttpAdapter server;

  setUp(() => server = RecordingHttpAdapter());

  test('the application is sent with its files as a phone and with the verified number', () async {
    final file = File('${Directory.systemTemp.createTempSync().path}/id.jpg')..writeAsBytesSync([1, 2, 3]);
    server.nextResponse = {'businessId': 'b', 'status': 'PENDING_REVIEW', 'accessToken': 'a', 'refreshToken': 'r'};

    final tokens = await ApiRegistrationRepository(server.client).register(
      RestaurantApplication(
        legalName: 'Chez Awa SARL',
        displayName: 'Chez Awa',
        phoneNumber: '+22370000001',
        email: 'awa@example.com',
        type: BusinessType.bakery,
        primaryCategoryId: 'meals',
        otherCategoryIds: const ['pizza', 'grill'],
        ownerName: 'Awa',
        ownerIdType: OwnerIdType.nationalId,
        documents: {RegistrationDocument.certificate: file.path},
        location: _location,
      ),
      password: 'un-mot-de-passe',
      onboardingToken: 'onboarding',
    );

    expect(tokens.accessToken, 'a');
    expect(server.path, '/api/v1/vendor/registration');
    expect(server.headers!['Authorization'], 'Bearer onboarding');
    final form = server.body! as FormData;
    expect(form.files.single.key, 'certificate');
    expect(form.files.single.value.contentType.toString(), 'image/jpeg');
    expect(form.fields.map((field) => '${field.key}=${field.value}'), [
      'device=PHONE',
      'password=un-mot-de-passe',
      'legalName=Chez Awa SARL',
      'displayName=Chez Awa',
      'businessPhoneNumber=+22370000001',
      'businessEmail=awa@example.com',
      'businessType=BAKERY_PATISSERIE',
      'primaryCategoryId=meals',
      'categoryIds=pizza',
      'categoryIds=grill',
      'ownerFullName=Awa',
      'ownerIdDocumentType=NATIONAL_ID',
    ]);
  });

  test('the address is sent with the open days only', () async {
    server.nextResponse = const <dynamic>[];

    await ApiRegistrationRepository(server.client).saveAddress(_location, accessToken: 'a');

    expect(server.headers!['Authorization'], 'Bearer a');
    expect(server.requests.last.method, 'POST');
    expect((server.body! as Map<String, dynamic>)['openingHours'], [
      {'dayOfWeek': 'MONDAY', 'opensAt': '08:00', 'closesAt': '01:30'},
    ]);
  });

  test('an address that already arrived is not created twice', () async {
    server.nextResponse = [
      {'id': 'one'},
    ];

    await ApiRegistrationRepository(server.client).saveAddress(_location, accessToken: 'a');

    expect(server.requests.single.method, 'GET');
  });

  test('the category tree is read with its children', () async {
    server.nextResponse = [
      {
        'id': 'meals',
        'name': 'Repas',
        'businessTypes': ['RESTAURANT'],
        'children': [
          {
            'id': 'pizza',
            'name': 'Pizza',
            'businessTypes': <String>[],
            'children': [
              {'id': 'thin', 'name': 'Fine', 'businessTypes': <String>[], 'children': <dynamic>[]},
            ],
          },
        ],
      },
    ];

    final meals = (await ApiRegistrationRepository(server.client).categories()).single;

    expect(meals.suits(BusinessType.restaurant), isTrue);
    expect(meals.descendants.map((category) => category.id), ['pizza', 'thin']);
  });

  group('the draft', () {
    late RegistrationDraft draft;
    const categories = [FakeRegistrationRepository.drinks, FakeRegistrationRepository.meals];

    setUp(() => draft = RegistrationDraft(phoneNumber: '+22370000001'));
    tearDown(() => draft.dispose());

    test('starts with the verified number', () => expect(draft.phone.text, '70000001'));

    test('takes the only category of a type, and asks when several fit', () {
      const bakery = BusinessCategory(id: 'bakery', name: 'Boulangerie', businessTypes: ['COFFEE_SHOP']);
      draft.chooseType(BusinessType.restaurant, [...categories, bakery]);
      expect(draft.category?.id, 'meals');
      draft.toggleOtherCategory('pizza');

      draft.chooseType(BusinessType.coffeeShop, [...categories, bakery]);
      expect(draft.category, isNull);
      expect(draft.otherCategoryIds, isEmpty);
      draft.chooseCategory(bakery);
      draft.chooseType(BusinessType.coffeeShop, [...categories, bakery]);
      expect(draft.category?.id, 'bakery');
    });

    test('a type without its own category may take any of them', () {
      expect(RegistrationDraft.categoriesFor(BusinessType.other, categories), categories);
    });

    test('a found place fills the neighborhood and the city, but never replaces what was typed', () {
      draft.address.neighborhood.text = 'Hippodrome';
      draft.address.choosePlace(
        const PickedLocation(latitude: 12.6, longitude: -8, neighborhood: 'Badalabougou', city: 'Bamako'),
      );

      expect(draft.address.neighborhood.text, 'Hippodrome');
      expect(draft.address.city.text, 'Bamako');
    });

    test('the street and the region come from the map', () {
      draft.address.neighborhood.text = 'Badalabougou';
      draft.address.city.text = 'Bamako';
      draft.address.choosePlace(
        const PickedLocation(latitude: 12.6, longitude: -8, street: 'Rue 111', region: 'District de Bamako'),
      );

      final address = draft.address.address;
      expect(address.name, 'Badalabougou');
      expect(address.address, 'Rue 111, Badalabougou');
      expect(address.province, 'District de Bamako');
    });

    test('a place the map cannot name keeps the neighborhood and the city that were typed', () {
      draft.address.neighborhood.text = 'Badalabougou';
      draft.address.city.text = 'Kati';
      draft.address.choosePlace(const PickedLocation(latitude: 12.7, longitude: -8));

      expect(draft.address.address.address, 'Badalabougou');
      expect(draft.address.address.province, 'Kati');
    });

    test('choosing another place forgets the street and the region of the first', () {
      draft.address.neighborhood.text = 'Badalabougou';
      draft.address.city.text = 'Bamako';
      draft.address
        ..choosePlace(const PickedLocation(latitude: 12.6, longitude: -8, street: 'Rue 111', region: 'Koulikoro'))
        ..choosePlace(const PickedLocation(latitude: 12.7, longitude: -8));

      expect(draft.address.address.address, 'Badalabougou');
      expect(draft.address.address.province, 'Bamako');
    });

    test('copies the hours of the first open day to the whole week', () {
      draft.openingWeek
        ..changeDay(const OpeningDay(weekday: DateTime.monday, isOpen: false))
        ..changeDay(const OpeningDay(weekday: DateTime.tuesday, opensAt: 600, closesAt: 60))
        ..copyFirstOpenDayToAll();

      expect(draft.openingWeek.days.every((day) => day.isOpen && day.opensAt == 600 && day.closesNextDay), isTrue);
    });

    test('a day that opens and closes at the same time is wrong unless it is closed', () {
      const day = OpeningDay(weekday: DateTime.monday, opensAt: 60, closesAt: 60);
      expect(day.hasValidHours, isFalse);
      expect(day.copyWith(isOpen: false).hasValidHours, isTrue);
    });
  });
}
