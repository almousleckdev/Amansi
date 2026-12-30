import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/restaurant/presentation/address_draft.dart';

import '../../support/test_location.dart';

void main() {
  AddressDraft editing({String? address, String province = 'District de Bamako'}) {
    final draft = AddressDraft(testAddress('Badalabougou', address: address, province: province));
    addTearDown(draft.dispose);
    return draft;
  }

  test('an untouched address has nothing to save', () {
    final draft = editing();
    expect((draft.isComplete, draft.hasChanges), (true, false));
    expect(draft.address.toJson(), testAddress('Badalabougou').toJson());
  });

  test('a new neighbourhood replaces the old one after the same street', () {
    final draft = editing()..neighborhood.text = 'Hippodrome';
    expect(draft.hasChanges, isTrue);
    expect((draft.address.name, draft.address.address), ('Hippodrome', 'Rue 12, Hippodrome'));
    expect((draft.address.province, draft.address.latitude), ('District de Bamako', 12.61));
  });

  test('an address without a street is only its neighbourhood', () {
    final draft = editing(address: 'Badalabougou')..neighborhood.text = 'Hippodrome';
    expect(draft.address.address, 'Hippodrome');
  });

  test('an address written on the web under another name is kept until the place changes', () {
    final draft = editing(address: 'Avenue de la Nation, porte 14')..neighborhood.text = 'Centre';
    expect(draft.address.address, 'Avenue de la Nation, porte 14');

    draft.choosePlace(const PickedLocation(latitude: 12.7, longitude: -8, street: 'Rue 5'));
    expect(draft.address.address, 'Rue 5, Centre');
    expect(draft.address.latitude, 12.7);
  });

  test('the region follows the city only when it was the city', () {
    expect((editing(province: 'Bamako')..city.text = 'Kati').address.province, 'Kati');
    expect((editing()..city.text = 'Kati').address.province, 'District de Bamako');
  });

  test('a cleared field cannot be saved', () {
    expect((editing()..city.text = ' ').isComplete, isFalse);
  });
}
