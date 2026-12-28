import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/features/wishlist/data/wishlist_entry_dto.dart';
import 'package:user_app/features/wishlist/data/wishlist_page_dto.dart';
import 'package:user_app/features/wishlist/data/wishlist_repository.dart';

class FakeWishlistRepository implements WishlistRepository {
  final Set<String> saved = {};
  List<WishlistEntryDto> entries = [];
  int pageSizeUsed = 20;
  ApiException? addFailure;
  ApiException? removeFailure;
  ApiException? loadFailure;
  final List<String> calls = [];
  double? lastLatitude;

  @override
  Future<WishlistPageDto> page({required int page, double? latitude, double? longitude}) async {
    calls.add('page:$page');
    lastLatitude = latitude;
    if (loadFailure != null) throw loadFailure!;
    final from = page * pageSizeUsed;
    final slice = entries.skip(from).take(pageSizeUsed).toList();
    return WishlistPageDto(items: slice, page: page, size: pageSizeUsed, total: entries.length);
  }

  @override
  Future<bool> isWishlisted(String businessId) async {
    calls.add('status:$businessId');
    return saved.contains(businessId);
  }

  @override
  Future<void> add(String businessId) async {
    calls.add('add:$businessId');
    if (addFailure != null) throw addFailure!;
    saved.add(businessId);
  }

  @override
  Future<void> remove(String businessId) async {
    calls.add('remove:$businessId');
    if (removeFailure != null) throw removeFailure!;
    saved.remove(businessId);
    entries = [
      for (final entry in entries)
        if (entry.businessId != businessId) entry,
    ];
  }
}

WishlistEntryDto wishlistEntry({
  String businessId = 'business-1',
  String name = 'Chez Awa',
  bool available = true,
  String? locationId = 'loc-1',
  String availability = 'OPEN',
  double? rating = 4.5,
  double? distance = 1200,
}) => WishlistEntryDto(
  businessId: businessId,
  locationId: available ? locationId : null,
  displayName: name,
  logoUrl: null,
  address: available ? 'ACI 2000, Bamako' : null,
  available: available,
  availability: available ? availability : null,
  canOrder: available,
  distanceMeters: distance,
  ratingAverage: rating,
  ratingCount: rating == null ? 0 : 12,
  addedAt: DateTime.utc(2026, 10, 8),
);
