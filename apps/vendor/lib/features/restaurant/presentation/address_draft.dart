import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:flutter/widgets.dart';

import '../../../core/forms/form_draft.dart';
import '../data/restaurant_address.dart';

class AddressDraft extends FormDraft {
  AddressDraft([RestaurantAddress? saved])
    : neighborhood = TextEditingController(text: saved?.name),
      city = TextEditingController(text: saved?.city) {
    if (saved != null) _restore(saved);
    markSaved();
    neighborhood.addListener(notifyListeners);
    city.addListener(notifyListeners);
  }

  final TextEditingController neighborhood;
  final TextEditingController city;

  LatLng? _position;
  String? _street;
  String? _region;
  String? _writtenAddress;

  LatLng? get position => _position;

  @override
  List<Object?> get content => [neighborhood.text.trim(), city.text.trim(), _position?.latitude, _position?.longitude];

  @override
  bool get isComplete =>
      ApplicationFieldChecks.isText(neighborhood.text) && ApplicationFieldChecks.isText(city.text) && _position != null;

  RestaurantAddress get address {
    final typedNeighborhood = neighborhood.text.trim();
    final typedCity = city.text.trim();
    return RestaurantAddress(
      name: typedNeighborhood,
      address: _writtenAddress ?? [?_street, typedNeighborhood].join(', '),
      city: typedCity,
      province: _region ?? typedCity,
      latitude: _position!.latitude,
      longitude: _position!.longitude,
    );
  }

  void choosePlace(PickedLocation place) {
    _position = LatLng(latitude: place.latitude, longitude: place.longitude);
    _street = place.street;
    _region = place.region;
    _writtenAddress = null;
    _fillIfEmpty(neighborhood, place.neighborhood);
    _fillIfEmpty(city, place.city);
    notifyListeners();
  }

  void _restore(RestaurantAddress saved) {
    _position = LatLng(latitude: saved.latitude, longitude: saved.longitude);
    _region = saved.province == saved.city ? null : saved.province;
    final afterStreet = ', ${saved.name}';
    if (saved.address.endsWith(afterStreet)) {
      _street = saved.address.substring(0, saved.address.length - afterStreet.length);
    } else if (saved.address != saved.name) {
      _writtenAddress = saved.address;
    }
  }

  void _fillIfEmpty(TextEditingController field, String? text) {
    if (field.text.trim().isEmpty) field.text = text ?? '';
  }

  @override
  void dispose() {
    neighborhood.dispose();
    city.dispose();
    super.dispose();
  }
}
