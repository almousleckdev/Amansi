import 'dart:io';

import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../data/business_category.dart';
import '../data/business_type.dart';
import '../data/owner_id_type.dart';
import '../data/registration_document.dart';
import '../data/restaurant_application.dart';
import '../../../core/forms/email_address.dart';
import '../../restaurant/data/new_location.dart';
import '../../restaurant/data/opening_day.dart';
import '../../restaurant/presentation/address_draft.dart';
import '../../restaurant/presentation/opening_week_draft.dart';

class RegistrationDraft extends ChangeNotifier {
  RegistrationDraft({required String phoneNumber}) : phone = TextEditingController(text: localDigitsOf(phoneNumber)) {
    for (final field in _fields) {
      field.addListener(notifyListeners);
    }
    address.addListener(notifyListeners);
    openingWeek.addListener(notifyListeners);
  }

  static const maximumUploadBytes = 14 * 1024 * 1024;

  final displayName = TextEditingController();
  final legalName = TextEditingController();
  final TextEditingController phone;
  final email = TextEditingController();
  final ownerName = TextEditingController();
  final address = AddressDraft();
  final openingWeek = OpeningWeekDraft(OpeningDay.wholeWeek);

  BusinessType? _type;
  BusinessCategory? _category;
  Set<String> _otherCategoryIds = const {};
  OwnerIdType? _ownerIdType;
  Map<RegistrationDocument, String> _documents = const {};
  bool _problemsShown = false;

  List<TextEditingController> get _fields => [displayName, legalName, phone, email, ownerName];

  BusinessType? get type => _type;
  BusinessCategory? get category => _category;
  Set<String> get otherCategoryIds => _otherCategoryIds;
  OwnerIdType? get ownerIdType => _ownerIdType;
  Map<RegistrationDocument, String> get documents => _documents;

  bool get problemsShown => _problemsShown;

  bool get phoneIsWrong => phone.text.isNotEmpty && !isValidMaliPhoneDigits(phone.text);

  bool get emailIsWrong => email.text.trim().isNotEmpty && !isValidEmailAddress(email.text);

  bool get isComplete =>
      [displayName, legalName].every((field) => ApplicationFieldChecks.isText(field.text)) &&
      ApplicationFieldChecks.isPersonName(ownerName.text) &&
      isValidMaliPhoneDigits(phone.text) &&
      isValidEmailAddress(email.text) &&
      _type != null &&
      _category != null &&
      _ownerIdType != null &&
      address.isComplete &&
      openingWeek.isComplete &&
      RegistrationDocument.values.every((document) => !document.required || _documents.containsKey(document));

  void showProblems() {
    _problemsShown = true;
    notifyListeners();
  }

  static List<BusinessCategory> categoriesFor(BusinessType? type, List<BusinessCategory> categories) {
    final suited = categories.where((category) => type != null && category.suits(type)).toList();
    return suited.isEmpty ? categories : suited;
  }

  void chooseType(BusinessType type, List<BusinessCategory> categories) {
    _type = type;
    final offered = categoriesFor(type, categories);
    if (offered.length == 1) {
      _setCategory(offered.single);
    } else if (!offered.any((category) => category.id == _category?.id)) {
      _setCategory(null);
    }
    notifyListeners();
  }

  void chooseCategory(BusinessCategory category) {
    _setCategory(category);
    notifyListeners();
  }

  void _setCategory(BusinessCategory? category) {
    if (category?.id == _category?.id) return;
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
    location: NewLocation(address: address.address, openingDays: openingWeek.days),
  );

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    address.dispose();
    openingWeek.dispose();
    super.dispose();
  }
}
