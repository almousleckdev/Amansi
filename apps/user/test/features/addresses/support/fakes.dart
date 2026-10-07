import 'package:user_app/features/addresses/data/recipient_gender.dart';
import 'package:user_app/features/addresses/data/address_dto.dart';
import 'package:user_app/features/addresses/data/address_repository.dart';
import 'package:user_app/features/addresses/data/selected_address_store.dart';

AddressDto buildAddress({
  String id = 'addr-1',
  String label = 'Home',
  double latitude = 12.6392,
  double longitude = -8.0029,
  String landmark = 'blue gate near Total station',
  String? deliveryNote,
  String recipientName = 'Awa Traore',
  String recipientPhone = '+22370000000',
  RecipientGender? recipientGender,
  String? street,
  String? neighborhood,
  String? city,
  String? buildingDetails,
  bool isDefault = false,
}) {
  final now = DateTime.parse('2026-09-27T12:00:00Z');
  return AddressDto(
    id: id,
    label: label,
    latitude: latitude,
    longitude: longitude,
    landmark: landmark,
    deliveryNote: deliveryNote,
    recipientName: recipientName,
    recipientPhone: recipientPhone,
    recipientGender: recipientGender,
    street: street,
    neighborhood: neighborhood,
    city: city,
    buildingDetails: buildingDetails,
    isDefault: isDefault,
    createdAt: now,
    updatedAt: now,
  );
}

class FakeAddressRepository implements AddressRepository {
  List<AddressDto> addresses = [];
  Exception? listError;
  Exception? createError;
  Exception? updateError;
  Exception? deleteError;
  Exception? makeDefaultError;
  AddressDto Function(Map<String, Object?> fields)? onCreate;
  AddressDto Function(String addressId, Map<String, Object?> fields)? onUpdate;
  String? lastMadeDefaultId;
  String? lastDeletedId;

  @override
  Future<List<AddressDto>> list() async {
    if (listError != null) throw listError!;
    return addresses;
  }

  @override
  Future<AddressDto> get(String addressId) async {
    return addresses.firstWhere((address) => address.id == addressId);
  }

  @override
  Future<AddressDto> create({
    required String label,
    required double latitude,
    required double longitude,
    required String landmark,
    String? deliveryNote,
    required String recipientName,
    required String recipientPhone,
    RecipientGender? recipientGender,
    String? street,
    String? neighborhood,
    String? city,
    String? buildingDetails,
  }) async {
    if (createError != null) throw createError!;
    final created =
        onCreate?.call({
          'label': label,
          'latitude': latitude,
          'longitude': longitude,
          'landmark': landmark,
          'deliveryNote': deliveryNote,
          'recipientName': recipientName,
          'recipientPhone': recipientPhone,
          'recipientGender': recipientGender,
          'street': street,
          'neighborhood': neighborhood,
          'city': city,
          'buildingDetails': buildingDetails,
        }) ??
        buildAddress(
          id: 'addr-${addresses.length + 1}',
          label: label,
          latitude: latitude,
          longitude: longitude,
          landmark: landmark,
          deliveryNote: deliveryNote,
          recipientName: recipientName,
          recipientPhone: recipientPhone,
          recipientGender: recipientGender,
          street: street,
          neighborhood: neighborhood,
          city: city,
          buildingDetails: buildingDetails,
        );
    addresses = [...addresses, created];
    return created;
  }

  @override
  Future<AddressDto> update({
    required String addressId,
    required String label,
    required double latitude,
    required double longitude,
    required String landmark,
    String? deliveryNote,
    required String recipientName,
    required String recipientPhone,
    RecipientGender? recipientGender,
    String? street,
    String? neighborhood,
    String? city,
    String? buildingDetails,
  }) async {
    if (updateError != null) throw updateError!;
    final existing = addresses.firstWhere((address) => address.id == addressId);
    final updated =
        onUpdate?.call(addressId, {
          'label': label,
          'latitude': latitude,
          'longitude': longitude,
          'landmark': landmark,
        }) ??
        buildAddress(
          id: addressId,
          label: label,
          latitude: latitude,
          longitude: longitude,
          landmark: landmark,
          deliveryNote: deliveryNote,
          recipientName: recipientName,
          recipientPhone: recipientPhone,
          recipientGender: recipientGender,
          street: street,
          neighborhood: neighborhood,
          city: city,
          buildingDetails: buildingDetails,
          isDefault: existing.isDefault,
        );
    addresses = [
      for (final a in addresses)
        if (a.id == addressId) updated else a,
    ];
    return updated;
  }

  @override
  Future<AddressDto> makeDefault(String addressId) async {
    if (makeDefaultError != null) throw makeDefaultError!;
    lastMadeDefaultId = addressId;
    addresses = [
      for (final a in addresses)
        if (a.id == addressId)
          buildAddress(
            id: a.id,
            label: a.label,
            latitude: a.latitude,
            longitude: a.longitude,
            landmark: a.landmark,
            deliveryNote: a.deliveryNote,
            recipientName: a.recipientName,
            recipientPhone: a.recipientPhone,
            recipientGender: a.recipientGender,
            street: a.street,
            neighborhood: a.neighborhood,
            city: a.city,
            buildingDetails: a.buildingDetails,
            isDefault: true,
          )
        else
          buildAddress(
            id: a.id,
            label: a.label,
            latitude: a.latitude,
            longitude: a.longitude,
            landmark: a.landmark,
            deliveryNote: a.deliveryNote,
            recipientName: a.recipientName,
            recipientPhone: a.recipientPhone,
            recipientGender: a.recipientGender,
            street: a.street,
            neighborhood: a.neighborhood,
            city: a.city,
            buildingDetails: a.buildingDetails,
            isDefault: false,
          ),
    ];
    return addresses.firstWhere((a) => a.id == addressId);
  }

  @override
  Future<void> delete(String addressId) async {
    if (deleteError != null) throw deleteError!;
    lastDeletedId = addressId;
    addresses = addresses.where((a) => a.id != addressId).toList();
  }
}

class FakeSelectedAddressStore implements SelectedAddressStore {
  String? stored;

  @override
  Future<String?> read() async => stored;

  @override
  Future<void> save(String addressId) async {
    stored = addressId;
  }

  @override
  Future<void> clear() async {
    stored = null;
  }
}
