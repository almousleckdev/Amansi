import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/features/profile/data/document_state.dart';
import 'package:rider_app/features/profile/data/driver_document_dto.dart';
import 'package:rider_app/features/profile/data/driver_me_dto.dart';
import 'package:rider_app/features/profile/data/driver_self_profile_dto.dart';
import 'package:rider_app/features/profile/data/self_profile_changes.dart';
import 'package:rider_app/features/profile/data/profile_repository.dart';

import 'dispatch_json.dart';

class FakeProfileRepository implements ProfileRepository {
  DriverMeDto profile = DriverMeDto.fromJson(driverMeJson());
  DriverSelfProfileDto selfProfileData = const DriverSelfProfileDto(
    status: 'APPROVED',
    firstName: 'Moussa',
    lastName: 'Diarra',
    province: 'Bamako',
    city: 'Bamako',
    vehicleType: 'CAR',
    plateNumber: 'BL 1234 MD',
    vehicleColor: 'Blanc',
    emergencyName: 'Aminata',
    emergencyRelationship: 'Soeur',
    emergencyPhone: '+22370000001',
  );
  List<DriverDocumentDto> documentList = [
    DriverDocumentDto(
      type: 'LICENSE_FRONT',
      uploaded: true,
      renewable: true,
      state: DocumentState.expired,
      expiresOn: DateTime(2026, 1, 5),
    ),
    const DriverDocumentDto(type: 'LICENSE_BACK', uploaded: true, renewable: true, state: DocumentState.noExpirySet),
    DriverDocumentDto(
      type: 'INSURANCE',
      uploaded: true,
      renewable: true,
      state: DocumentState.valid,
      expiresOn: DateTime(2027, 5, 1),
    ),
    const DriverDocumentDto(
      type: 'NATIONAL_ID_FRONT',
      uploaded: true,
      renewable: false,
      state: DocumentState.noExpirySet,
    ),
  ];
  final List<String> renewedDocuments = [];
  final List<String> expiryUpdates = [];
  SelfProfileChanges? savedChanges;
  String? uploadedPhoto;
  ApiException? saveError;
  ApiException? deleteError;
  int deleteCalls = 0;

  @override
  Future<DriverMeDto> me() async => profile;

  @override
  Future<DriverSelfProfileDto> selfProfile() async => selfProfileData;

  @override
  Future<void> updateSelfProfile(SelfProfileChanges changes) async {
    final error = saveError;
    if (error != null) throw error;
    savedChanges = changes;
  }

  @override
  Future<String> replacePhoto(String filePath) async {
    uploadedPhoto = filePath;
    return 'https://files.example/new-photo.jpg';
  }

  @override
  Future<List<DriverDocumentDto>> documents() async => documentList;

  @override
  Future<void> renewDocument(String type, String filePath, DateTime expiresOn) async {
    final error = saveError;
    if (error != null) throw error;
    renewedDocuments.add('$type|$filePath|${expiresOn.year}-${expiresOn.month}-${expiresOn.day}');
  }

  @override
  Future<void> setDocumentExpiry(String type, DateTime expiresOn) async {
    expiryUpdates.add('$type|${expiresOn.year}');
  }

  @override
  Future<void> deleteAccount(String password) async {
    deleteCalls++;
    final error = deleteError;
    if (error != null) throw error;
  }
}
