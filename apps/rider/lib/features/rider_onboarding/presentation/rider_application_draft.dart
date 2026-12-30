import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/widgets.dart';

import '../data/driver_profile_dto.dart';
import '../data/rider_age_rule.dart';
import '../data/rider_application.dart';
import '../data/rider_vehicle.dart';

class RiderApplicationDraft extends ChangeNotifier {
  RiderApplicationDraft(DriverProfileDto profile, {required this.today})
    : firstName = TextEditingController(text: profile.firstName),
      lastName = TextEditingController(text: profile.lastName),
      city = TextEditingController(text: profile.city),
      emergencyName = TextEditingController(text: profile.emergencyContactName),
      emergencyRelationship = TextEditingController(text: profile.emergencyContactRelationship),
      emergencyPhone = TextEditingController(text: profile.emergencyContactPhone),
      nationalId = TextEditingController(text: profile.nationalIdNumber),
      plate = TextEditingController(text: profile.plateNumber),
      color = TextEditingController(text: profile.vehicleColor),
      _vehicle = RiderVehicle.fromApi(profile.vehicleType),
      _dateOfBirth = profile.dateOfBirth,
      _workType = profile.workType,
      _gender = profile.gender {
    for (final field in _fields) {
      field.addListener(notifyListeners);
    }
  }

  final DateTime Function() today;
  final TextEditingController firstName;
  final TextEditingController lastName;
  final TextEditingController city;
  final TextEditingController emergencyName;
  final TextEditingController emergencyRelationship;
  final TextEditingController emergencyPhone;
  final TextEditingController nationalId;
  final TextEditingController plate;
  final TextEditingController color;

  RiderVehicle? _vehicle;
  DateTime? _dateOfBirth;
  String? _workType;
  String? _gender;
  bool _problemsShown = false;

  List<TextEditingController> get _fields => [
    firstName,
    lastName,
    city,
    emergencyName,
    emergencyRelationship,
    emergencyPhone,
    nationalId,
    plate,
    color,
  ];

  RiderVehicle? get vehicle => _vehicle;
  DateTime? get dateOfBirth => _dateOfBirth;
  String? get workType => _workType;
  String? get gender => _gender;
  bool get problemsShown => _problemsShown;

  bool get motorised => _vehicle?.motorised ?? false;

  bool get isOldEnough {
    final birth = _dateOfBirth;
    return birth != null && RiderAgeRule.isOldEnough(birth, today());
  }

  bool get isComplete =>
      _vehicle != null &&
      isOldEnough &&
      [firstName, lastName, emergencyName].every((field) => ApplicationFieldChecks.isPersonName(field.text)) &&
      [city, emergencyRelationship, if (motorised) color].every((field) => ApplicationFieldChecks.isText(field.text)) &&
      [nationalId, if (motorised) plate].every((field) => ApplicationFieldChecks.isReferenceNumber(field.text)) &&
      ApplicationFieldChecks.isContactPhone(emergencyPhone.text);

  void chooseVehicle(RiderVehicle vehicle) {
    _vehicle = vehicle;
    notifyListeners();
  }

  void chooseDateOfBirth(DateTime date) {
    _dateOfBirth = date;
    notifyListeners();
  }

  void chooseWorkType(String workType) {
    _workType = workType;
    notifyListeners();
  }

  void chooseGender(String gender) {
    _gender = gender;
    notifyListeners();
  }

  void showProblems() {
    _problemsShown = true;
    notifyListeners();
  }

  RiderApplication toApplication() => RiderApplication(
    firstName: firstName.text.trim(),
    lastName: lastName.text.trim(),
    city: city.text.trim(),
    dateOfBirth: _dateOfBirth!,
    workType: _workType,
    gender: _gender,
    emergencyName: emergencyName.text.trim(),
    emergencyRelationship: emergencyRelationship.text.trim(),
    emergencyPhone: emergencyPhone.text.trim(),
    nationalIdNumber: nationalId.text.trim(),
    vehicle: _vehicle!,
    plateNumber: motorised ? plate.text.trim() : null,
    vehicleColor: motorised ? color.text.trim() : null,
  );

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }
}
