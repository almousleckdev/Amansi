import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/profile/data/customer_profile_repository.dart';

class FakeCustomerProfileRepository implements CustomerProfileRepository {
  FakeCustomerProfileRepository({
    this.profile = const CustomerProfileDto(
      id: 'u1',
      phoneNumber: '+22370000000',
      name: 'Existing Name',
      email: 'existing@example.com',
    ),
  });

  bool deleteCalled = false;
  String? deletePassword;
  String? savedName;
  String? savedEmail;
  int replaceAvatarCallCount = 0;
  CustomerProfileDto profile;
  Exception? getProfileError;
  Exception? replaceAvatarError;
  Exception? deleteError;

  @override
  Future<CustomerProfileDto> getProfile() async {
    if (getProfileError != null) throw getProfileError!;
    return profile;
  }

  @override
  Future<CustomerProfileDto> updateProfile({String? name, String? email}) async {
    savedName = name;
    savedEmail = email;
    return CustomerProfileDto(id: 'u1', name: name, email: email);
  }

  @override
  Future<CustomerProfileDto> replaceAvatar(String filePath) async {
    replaceAvatarCallCount++;
    if (replaceAvatarError != null) throw replaceAvatarError!;
    return const CustomerProfileDto(id: 'u1');
  }

  @override
  Future<void> deleteAccount({String? password}) async {
    deleteCalled = true;
    deletePassword = password;
    if (deleteError != null) throw deleteError!;
  }
}
