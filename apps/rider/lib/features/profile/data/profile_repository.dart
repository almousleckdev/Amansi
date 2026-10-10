import 'driver_document_dto.dart';
import 'driver_me_dto.dart';
import 'driver_self_profile_dto.dart';
import 'self_profile_changes.dart';

abstract interface class ProfileRepository {
  Future<DriverMeDto> me();

  Future<DriverSelfProfileDto> selfProfile();

  Future<void> updateSelfProfile(SelfProfileChanges changes);

  Future<String> replacePhoto(String filePath);

  Future<List<DriverDocumentDto>> documents();

  Future<void> renewDocument(String type, String filePath, DateTime expiresOn);

  Future<void> setDocumentExpiry(String type, DateTime expiresOn);

  Future<void> deleteAccount(String password);
}
