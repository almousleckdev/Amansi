import 'dart:io';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:flutter/widgets.dart';

import '../data/business_category.dart';
import '../data/business_type.dart';
import '../data/opening_day.dart';
import '../data/owner_id_type.dart';
import '../data/registration_document.dart';
import '../data/restaurant_address.dart';
import '../data/restaurant_application.dart';

class RegistrationDraft extends ChangeNotifier {
  RegistrationDraft({required String phoneNumber}) : phone = TextEditingController(text: localDigitsOf(phoneNumber)) {
    for (final field in _fields) {
      field.addListener(notifyListeners);
    }
  }

  static const maximumUploadBytes = 14 * 1024 * 1024;
  static const _shortestName = 2;
  static const _shortestAddress = 3;
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final displayName = TextEditingController();
  final legalName = TextEditingController();
  final TextEditingController phone;
  final email = TextEditingController();
  final locationName = TextEditingController();
  final address = TextEditingController();
  final city = TextEditingController();
  final province = TextEditingController();
  final ownerName = TextEditingController();

  BusinessType? _type;
  BusinessCategory? _category;
  bool _categoryChosenByHand = false;
  Set<String> _otherCategoryIds = const {};
  OwnerIdType? _ownerIdType;
  LatLng? _position;
  List<OpeningDay> _openingDays = OpeningDay.wholeWeek;
  Map<RegistrationDocument, String> _documents = const {};

  List<TextEditingController> get _fields => [
    displayName,
    legalName,
    phone,
    email,
    locationName,
    address,
    city,
    province,
    ownerName,
  ];

  BusinessType? get type => _type;
  BusinessCategory? get category => _category;
  Set<String> get otherCategoryIds => _otherCategoryIds;
  OwnerIdType? get ownerIdType => _ownerIdType;
  LatLng? get position => _position;
  List<OpeningDay> get openingDays => _openingDays;
  Map<RegistrationDocument, String> get documents => _documents;

  bool get phoneIsWrong => phone.text.isNotEmpty && !isValidMaliPhoneDigits(phone.text);

  bool get emailIsWrong => email.text.trim().isNotEmpty && !_emailPattern.hasMatch(email.text.trim());

  bool get isOpenSomeDay => _openingDays.any((day) => day.isOpen);

  bool get isComplete =>
      _hasAtLeast(displayName, _shortestName) &&
      _hasAtLeast(legalName, _shortestName) &&
      _hasAtLeast(ownerName, _shortestName) &&
      _hasAtLeast(address, _shortestAddress) &&
      _hasAtLeast(locationName, 1) &&
      _hasAtLeast(city, 1) &&
      _hasAtLeast(province, 1) &&
      isValidMaliPhoneDigits(phone.text) &&
      _emailPattern.hasMatch(email.text.trim()) &&
      _type != null &&
      _category != null &&
      _ownerIdType != null &&
      _position != null &&
      isOpenSomeDay &&
      _openingDays.every((day) => day.hasValidHours) &&
      RegistrationDocument.values.every((document) => !document.required || _documents.containsKey(document));

  bool _hasAtLeast(TextEditingController field, int length) => field.text.trim().length >= length;

  void chooseType(BusinessType type, List<BusinessCategory> categories) {
    _type = type;
    final suggested = categories.where((category) => category.suits(type)).firstOrNull;
    if (!_categoryChosenByHand && suggested != null) _setCategory(suggested);
    notifyListeners();
  }

  void chooseCategory(BusinessCategory category) {
    _categoryChosenByHand = true;
    _setCategory(category);
    notifyListeners();
  }

  void _setCategory(BusinessCategory category) {
    if (category.id == _category?.id) return;
    _category = category;
    _otherCategoryIds = const {};
  }

  void toggleOtherCategory(String id) {
    _otherCategoryIds = _otherCategoryIds.contains(id)
        ? _otherCategoryIds.difference({id})
        : {..._otherCategoryIds, id};
    notifyListeners();
  }

  void chooseOwnerIdType(OwnerIdType type) {
    _ownerIdType = type;
    notifyListeners();
  }

  void choosePosition(LatLng position) {
    _position = position;
    notifyListeners();
  }

  void changeDay(OpeningDay changed) {
    _openingDays = [for (final day in _openingDays) day.weekday == changed.weekday ? changed : day];
    notifyListeners();
  }

  void copyFirstOpenDayToAll() {
    final source = _openingDays.where((day) => day.isOpen).firstOrNull;
    if (source == null) return;
    _openingDays = [
      for (final day in _openingDays) day.copyWith(isOpen: true, opensAt: source.opensAt, closesAt: source.closesAt),
    ];
    notifyListeners();
  }

  bool addDocument(RegistrationDocument document, String path) {
    final next = {..._documents, document: path};
    final size = next.values.fold(0, (total, file) => total + File(file).lengthSync());
    if (size > maximumUploadBytes) return false;
    _documents = next;
    notifyListeners();
    return true;
  }

  RestaurantApplication toApplication() => RestaurantApplication(
    legalName: legalName.text.trim(),
    displayName: displayName.text.trim(),
    phoneNumber: toE164(phone.text),
    email: email.text.trim(),
    type: _type!,
    primaryCategoryId: _category!.id,
    otherCategoryIds: _otherCategoryIds.toList(),
    ownerName: ownerName.text.trim(),
    ownerIdType: _ownerIdType!,
    documents: _documents,
    address: RestaurantAddress(
      name: locationName.text.trim(),
      address: address.text.trim(),
      city: city.text.trim(),
      province: province.text.trim(),
      latitude: _position!.latitude,
      longitude: _position!.longitude,
      openingDays: _openingDays,
    ),
  );

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }
}
