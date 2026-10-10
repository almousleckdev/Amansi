# Customer App Saved Addresses Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give the Flutter customer app (`apps/user`) its first real feature beyond auth — saved
delivery addresses (list, create, edit, delete, set default) — against the already-implemented
`addressesgeo` backend, plus the authenticated-networking foundation every later customer-app
feature will reuse.

**Architecture:** Extend the existing hand-rolled `ApiClient`/`AuthTokenStore` in place (new HTTP
verbs, a token-attaching + refresh-on-401 Dio interceptor) rather than building the shared
`amansi_core` package. Add one new feature module, `features/addresses/`, following the same
data/presentation split and Riverpod-provider style already used by `features/user_auth/`. Address
creation/editing uses a map with a draggable pin plus Google Places (New) text search, called
directly over `dio` — no new third-party Places package.

**Tech Stack:** Flutter, Riverpod (`flutter_riverpod: ^2.6.1`), `dio: ^5.7.0`,
`flutter_secure_storage: ^9.2.2`, `google_maps_flutter: ^2.18.1`, `geolocator: ^14.0.2`,
`amansi_design_system` (local package).

**Spec:** `docs/superpowers/specs/2026-09-27-customer-addresses-design.md`

## Global Constraints

- French (`app_fr.arb`) is the template ARB and must get every new string first; English
  (`app_en.arb`) must stay complete alongside it — no string ships in only one language.
- No comments in Dart source (`CLAUDE.md`): code must read clearly through naming and structure.
- Every field limit mirrors the backend exactly: label 1–50, landmark 3–200, recipientName 1–100,
  recipientPhone E.164 via the existing Mali-only `isValidLocalPhoneDigits`/`toE164` helpers,
  street ≤200, neighborhood ≤100, city ≤100, buildingDetails ≤200, deliveryNote ≤200 — the backend
  stays authoritative; client validation is instant feedback only.
- `ApiClient`'s existing constructor signature (`ApiClient({required String baseUrl})`) must not
  change — `FakeUserAuthRepository` in `test/features/user_auth/support/fakes.dart` constructs one
  with only `baseUrl` today, and that must keep compiling unchanged.
- No new pub dependency for HTTP mocking or Places search — fakes are hand-written subclasses
  (matching `test/features/user_auth/support/fakes.dart`), and Places calls go through `dio`
  directly, matching this codebase's existing pattern of calling Google's APIs directly
  (`web/vendor/components/forms/location-map-picker.tsx`).
- The customer's own account-phone field stays untouched — `PhoneNumberField` and
  `isValidLocalPhoneDigits`/`toE164` are reused as-is for the address's `recipientPhone`, not
  duplicated.

## Review Focus

- **A 401 arrives while two or more requests are in flight at once.** Because the backend rotates
  the refresh token on every use (`CustomerAuthenticationService.refresh` →
  `tokenService.rotateRefreshToken`), a naive interceptor that refreshes once per failing request
  would have the second refresh call fail with an already-invalidated refresh token and wrongly log
  the customer out. Task 2's single-flight test pins this.
- **The refresh token itself is invalid or the refresh call fails.** The interceptor must clear the
  token store and surface a distinct `sessionExpired` error rather than retrying forever or leaving
  a stale token behind. Task 2's tests cover this.
- **A customer with zero saved addresses opens the address picker or the app resolves the active
  address.** `selectedAddressProvider` must resolve to `null`, not throw, and the list screen must
  show the empty state, not a blank screen. Task 5 and Task 8's tests cover this.
- **The stored selected-address id points at an address that was since deleted.** `build()` in
  Task 5 must fall back to the default (or `null`) rather than surfacing a stale, unusable
  selection.
- **The 10-saved-addresses limit (409) and a plain validation failure (400) on the form.** These
  must show distinct, specific messages, not the same generic error banner. Task 10's tests cover
  both.

---

## File Structure

**New:**
- `apps/user/lib/core/network/auth_interceptor.dart` — `AuthInterceptor`, `sessionExpiredMarker`
- `apps/user/lib/features/addresses/data/address_dto.dart` — `AddressDto`
- `apps/user/lib/features/addresses/data/address_repository.dart` — `AddressRepository`
- `apps/user/lib/features/addresses/data/selected_address_store.dart` — `SelectedAddressStore`
- `apps/user/lib/features/addresses/data/place_autocomplete_service.dart` — `PlacePrediction`,
  `ResolvedPlace`, `PlaceLookupException`, `PlaceAutocompleteService`
- `apps/user/lib/features/addresses/data/location_service.dart` — `LocationPermissionStatus`,
  `LatLng`, `LocationService`, `GeolocatorLocationService`
- `apps/user/lib/features/addresses/presentation/providers/address_list_provider.dart` —
  `addressListProvider`
- `apps/user/lib/features/addresses/presentation/providers/selected_address_provider.dart` —
  `selectedAddressProvider`
- `apps/user/lib/features/addresses/presentation/widgets/address_label_badge.dart` —
  `AddressLabel`, `AddressLabelBadge`
- `apps/user/lib/features/addresses/presentation/widgets/address_list_tile.dart` —
  `AddressListTile`
- `apps/user/lib/features/addresses/presentation/widgets/address_map_picker.dart` —
  `AddressMapPicker`, `PickedLocation`
- `apps/user/lib/features/addresses/presentation/screens/address_list_screen.dart` —
  `AddressListScreen`
- `apps/user/lib/features/addresses/presentation/screens/address_form_screen.dart` —
  `AddressFormScreen`
- `apps/user/test/features/addresses/support/fakes.dart`
- `apps/user/test/core/network/auth_interceptor_test.dart`
- `apps/user/test/features/addresses/data/address_repository_test.dart`
- `apps/user/test/features/addresses/presentation/selected_address_provider_test.dart`
- `apps/user/test/features/addresses/address_list_screen_test.dart`
- `apps/user/test/features/addresses/address_map_picker_test.dart`
- `apps/user/test/features/addresses/address_form_screen_test.dart`

**Modified:**
- `apps/user/lib/core/network/api_client.dart` — add `get`/`put`/`delete`
- `apps/user/lib/core/network/api_exception.dart` — add `ApiErrorKind.sessionExpired`
- `apps/user/lib/core/network/api_error_localizer.dart` — localize `sessionExpired`
- `apps/user/lib/core/providers/network_providers.dart` — attach the interceptor;
  add `addressRepositoryProvider`, `selectedAddressStoreProvider`,
  `placeAutocompleteServiceProvider`, `locationServiceProvider`
- `apps/user/lib/core/config/env_config.dart` — add `placesApiKey`
- `apps/user/lib/features/home/presentation/screens/home_screen.dart` — temporary "My addresses"
  entry point
- `apps/user/lib/l10n/app_fr.arb`, `apps/user/lib/l10n/app_en.arb` — new strings

---

### Task 1: `ApiClient` HTTP verbs and the `sessionExpired` error kind

**Files:**
- Modify: `apps/user/lib/core/network/api_client.dart`
- Modify: `apps/user/lib/core/network/api_exception.dart`
- Modify: `apps/user/lib/core/network/api_error_localizer.dart`
- Modify: `apps/user/lib/l10n/app_fr.arb`, `apps/user/lib/l10n/app_en.arb`
- Test: `apps/user/test/core/network/api_client_test.dart`

**Interfaces:**
- Produces: `ApiClient.get(String path, {Map<String, dynamic>? queryParameters, String?
  bearerToken})`, `ApiClient.put(String path, {Object? data, String? bearerToken})`,
  `ApiClient.delete(String path, {String? bearerToken})`, all returning `Future<Response<dynamic>>`
  and going through the same error mapping as the existing `post`. `ApiErrorKind.sessionExpired`.
  `sessionExpiredMarker` (a `String` constant `ApiClient._mapError` checks before its existing
  status-code switch) — Task 2 sets this on the `DioException.error` field it rejects with.

- [ ] **Step 1: Write the failing test for the new verbs and the session-expired mapping**

```dart
// apps/user/test/core/network/api_client_test.dart
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/network/session_expired_marker.dart';

class _FixedAdapter implements HttpClientAdapter {
  _FixedAdapter(this.statusCode, this.body);

  final int statusCode;
  final Map<String, dynamic> body;
  String? lastMethod;
  String? lastPath;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastMethod = options.method;
    lastPath = options.path;
    return ResponseBody.fromString(
      '{}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('get issues a GET request and returns the response', () async {
    final adapter = _FixedAdapter(200, const {'ok': true});
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;

    await client.get('/api/v1/customer/addresses');

    expect(adapter.lastMethod, 'GET');
    expect(adapter.lastPath, '/api/v1/customer/addresses');
  });

  test('put issues a PUT request with a body', () async {
    final adapter = _FixedAdapter(200, const {'ok': true});
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;

    await client.put('/api/v1/customer/addresses/a1', data: {'label': 'Home'});

    expect(adapter.lastMethod, 'PUT');
  });

  test('delete issues a DELETE request', () async {
    final adapter = _FixedAdapter(204, const {});
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;

    await client.delete('/api/v1/customer/addresses/a1');

    expect(adapter.lastMethod, 'DELETE');
  });

  test('a DioException carrying the session-expired marker maps to ApiErrorKind.sessionExpired', () async {
    final adapter = _FixedAdapter(401, const {'detail': 'unauthorized'});
    final client = ApiClient(baseUrl: 'http://unused.invalid')
      ..dio.httpClientAdapter = adapter
      ..dio.interceptors.add(
        InterceptorsWrapper(
          onError: (err, handler) => handler.reject(
            DioException(requestOptions: err.requestOptions, error: sessionExpiredMarker),
          ),
        ),
      );

    await expectLater(
      client.get('/api/v1/customer/addresses'),
      throwsA(isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.sessionExpired)),
    );
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/core/network/api_client_test.dart`
Expected: FAIL — `get`/`put`/`delete` and `session_expired_marker.dart` don't exist yet, and
`ApiErrorKind.sessionExpired` doesn't exist.

- [ ] **Step 3: Create the shared marker constant**

```dart
// apps/user/lib/core/network/session_expired_marker.dart
const sessionExpiredMarker = 'AMANSI_SESSION_EXPIRED';
```

- [ ] **Step 4: Add `sessionExpired` to `ApiErrorKind`**

In `apps/user/lib/core/network/api_exception.dart`, add `sessionExpired` to the `ApiErrorKind`
enum (after `unknown`):

```dart
enum ApiErrorKind {
  validation,
  invalidCredentials,
  rateLimited,
  expired,
  domainRuleViolated,
  passwordNotSet,
  accountNotFound,
  accountBlocked,
  accountDeleted,
  network,
  unknown,
  sessionExpired,
}
```

- [ ] **Step 5: Add the new verbs and the marker check to `ApiClient`**

Replace the full contents of `apps/user/lib/core/network/api_client.dart`:

```dart
import 'package:dio/dio.dart';
import 'api_exception.dart';
import 'session_expired_marker.dart';

class ApiClient {
  ApiClient({required String baseUrl})
      : dio = Dio(BaseOptions(baseUrl: baseUrl, connectTimeout: const Duration(seconds: 15)));

  final Dio dio;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    String? bearerToken,
  }) async {
    try {
      return await dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: bearerToken != null ? Options(headers: {'Authorization': 'Bearer $bearerToken'}) : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<dynamic>> post(String path, {Object? data, String? bearerToken}) async {
    try {
      return await dio.post<dynamic>(
        path,
        data: data,
        options: bearerToken != null ? Options(headers: {'Authorization': 'Bearer $bearerToken'}) : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<dynamic>> put(String path, {Object? data, String? bearerToken}) async {
    try {
      return await dio.put<dynamic>(
        path,
        data: data,
        options: bearerToken != null ? Options(headers: {'Authorization': 'Bearer $bearerToken'}) : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<dynamic>> delete(String path, {String? bearerToken}) async {
    try {
      return await dio.delete<dynamic>(
        path,
        options: bearerToken != null ? Options(headers: {'Authorization': 'Bearer $bearerToken'}) : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  ApiException _mapError(DioException error) {
    if (error.error == sessionExpiredMarker) {
      return const ApiException(kind: ApiErrorKind.sessionExpired);
    }

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const ApiException(kind: ApiErrorKind.network);
    }

    final status = error.response?.statusCode;
    final body = error.response?.data;
    final detail = body is Map ? body['detail'] as String? : null;
    final code = body is Map ? body['code'] as String? : null;
    final errors = body is Map && body['errors'] is List
        ? (body['errors'] as List).map((e) => e.toString()).toList()
        : const <String>[];

    switch (status) {
      case 400:
        return ApiException(kind: ApiErrorKind.validation, detail: detail, fieldErrors: errors);
      case 401:
        return ApiException(kind: ApiErrorKind.invalidCredentials, detail: detail);
      case 404:
        return ApiException(kind: ApiErrorKind.accountNotFound, detail: detail);
      case 403:
        if (detail == 'PASSWORD_NOT_SET') {
          return ApiException(kind: ApiErrorKind.passwordNotSet, detail: detail);
        }
        if (code == 'ACCOUNT_BLOCKED') {
          return ApiException(kind: ApiErrorKind.accountBlocked, detail: detail);
        }
        if (code == 'ACCOUNT_DELETED') {
          return ApiException(kind: ApiErrorKind.accountDeleted, detail: detail);
        }
        return ApiException(kind: ApiErrorKind.unknown, detail: detail);
      case 409:
        return ApiException(kind: ApiErrorKind.domainRuleViolated, detail: detail);
      case 410:
        return ApiException(kind: ApiErrorKind.expired, detail: detail);
      case 422:
        return ApiException(kind: ApiErrorKind.domainRuleViolated, detail: detail);
      case 429:
        return ApiException(kind: ApiErrorKind.rateLimited, detail: detail);
      default:
        return ApiException(kind: ApiErrorKind.unknown, detail: detail);
    }
  }
}
```

Note the added `case 409:` — the existing switch had no 409 branch (nothing needed it yet); the
10-saved-addresses conflict returns 409 with `code: "CONFLICT"`, so it now maps to
`domainRuleViolated` alongside 422, and Task 10 checks `detail`/`code` to show the specific message.

- [ ] **Step 6: Add `errorGeneric`-style strings for the session-expired case**

In `apps/user/lib/l10n/app_fr.arb`, add near the other error strings:

```json
"sessionExpired": "Votre session a expiré. Veuillez vous reconnecter.",
```

In `apps/user/lib/l10n/app_en.arb`, add the matching key:

```json
"sessionExpired": "Your session expired. Please sign in again.",
```

- [ ] **Step 7: Localize the new error kind**

In `apps/user/lib/core/network/api_error_localizer.dart`, add a case before `case
ApiErrorKind.unknown:`:

```dart
    case ApiErrorKind.sessionExpired:
      return l10n.sessionExpired;
```

- [ ] **Step 8: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/core/network/api_client_test.dart`
Expected: PASS (4 tests)

- [ ] **Step 9: Run the full existing suite to confirm nothing else broke**

Run: `cd apps/user && flutter test`
Expected: PASS — `FakeUserAuthRepository`'s `ApiClient(baseUrl: 'http://unused.invalid')` call
still compiles since the constructor signature didn't change.

- [ ] **Step 10: Commit**

```bash
cd apps/user
git add lib/core/network/api_client.dart lib/core/network/api_exception.dart \
  lib/core/network/api_error_localizer.dart lib/core/network/session_expired_marker.dart \
  lib/l10n/app_fr.arb lib/l10n/app_en.arb test/core/network/api_client_test.dart
git commit -m "feat: add get/put/delete and a session-expired error kind to ApiClient"
```

---

### Task 2: `AuthInterceptor` — token attach, refresh-on-401, single-flight

**Files:**
- Create: `apps/user/lib/core/network/auth_interceptor.dart`
- Test: `apps/user/test/core/network/auth_interceptor_test.dart`

**Interfaces:**
- Consumes: `ApiClient.dio` (`Dio`, public field, Task 1's unchanged constructor), `AuthTokenStore`
  (`readAccessToken`, `readRefreshToken`, `saveTokenPair`, `clear` — all already exist), `TokenPair`
  and `TokenPair.fromJson` (`apps/user/lib/features/user_auth/data/token_pair.dart`, already
  exists, unchanged), `sessionExpiredMarker` (Task 1).
- Produces: `AuthInterceptor(dio: Dio, tokenStore: AuthTokenStore)` — a `dio.Interceptor` that
  Task 4's `network_providers.dart` change attaches to the shared `apiClientProvider`'s `Dio`.

- [ ] **Step 1: Write the failing tests**

```dart
// apps/user/test/core/network/auth_interceptor_test.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/auth_interceptor.dart';
import 'package:user_app/core/network/auth_token_store.dart';

class _FakeAuthTokenStore extends AuthTokenStore {
  String? accessToken = 'expired-access';
  String? refreshToken = 'valid-refresh';

  @override
  Future<void> saveTokenPair({required String accessToken, required String refreshToken}) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
  }
}

class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter({this.refreshShouldFail = false});

  final bool refreshShouldFail;
  int refreshCallCount = 0;
  int protectedCallCount = 0;

  ResponseBody _json(Map<String, dynamic> body, int statusCode) => ResponseBody.fromString(
        jsonEncode(body),
        statusCode,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/v1/customer/auth/refresh') {
      refreshCallCount++;
      if (refreshShouldFail) {
        return _json({'detail': 'invalid refresh token'}, 401);
      }
      return _json({'accessToken': 'fresh-access', 'refreshToken': 'fresh-refresh'}, 200);
    }

    protectedCallCount++;
    final header = options.headers['Authorization'] as String?;
    if (header == 'Bearer fresh-access') {
      return _json({'ok': true}, 200);
    }
    return _json({'detail': 'unauthorized'}, 401);
  }

  @override
  void close({bool force = false}) {}
}

Dio _buildDio(_ScriptedAdapter adapter, _FakeAuthTokenStore tokenStore) {
  final dio = Dio(BaseOptions(baseUrl: 'http://unused.invalid'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(AuthInterceptor(dio: dio, tokenStore: tokenStore));
  return dio;
}

void main() {
  test('attaches the stored access token to a customer request', () async {
    final adapter = _ScriptedAdapter();
    final tokenStore = _FakeAuthTokenStore()..accessToken = 'fresh-access';
    final dio = _buildDio(adapter, tokenStore);

    await dio.get<dynamic>('/api/v1/customer/addresses');

    expect(adapter.protectedCallCount, 1);
  });

  test('leaves a request that already carries an explicit Authorization header untouched', () async {
    final adapter = _ScriptedAdapter();
    final tokenStore = _FakeAuthTokenStore()..accessToken = 'stale-token-never-used';
    final dio = _buildDio(adapter, tokenStore);

    await dio.post<dynamic>(
      '/api/v1/customer/auth/verify-phone/otp/request',
      options: Options(headers: {'Authorization': 'Bearer explicit-verification-token'}),
      data: {'phoneNumber': '+22370000000'},
    );

    expect(adapter.refreshCallCount, 0);
  });

  test('refreshes once on a 401 and retries the original request with the new token', () async {
    final adapter = _ScriptedAdapter();
    final tokenStore = _FakeAuthTokenStore();
    final dio = _buildDio(adapter, tokenStore);

    final response = await dio.get<dynamic>('/api/v1/customer/addresses');

    expect(response.statusCode, 200);
    expect(adapter.refreshCallCount, 1);
    expect(tokenStore.accessToken, 'fresh-access');
    expect(tokenStore.refreshToken, 'fresh-refresh');
  });

  test('concurrent 401s share exactly one refresh call', () async {
    final adapter = _ScriptedAdapter();
    final tokenStore = _FakeAuthTokenStore();
    final dio = _buildDio(adapter, tokenStore);

    final results = await Future.wait([
      dio.get<dynamic>('/api/v1/customer/addresses'),
      dio.get<dynamic>('/api/v1/customer/addresses'),
      dio.get<dynamic>('/api/v1/customer/addresses'),
    ]);

    expect(results.every((r) => r.statusCode == 200), isTrue);
    expect(adapter.refreshCallCount, 1);
  });

  test('a failed refresh clears the token store and rejects with the session-expired marker', () async {
    final adapter = _ScriptedAdapter(refreshShouldFail: true);
    final tokenStore = _FakeAuthTokenStore();
    final dio = _buildDio(adapter, tokenStore);

    await expectLater(
      dio.get<dynamic>('/api/v1/customer/addresses'),
      throwsA(isA<DioException>().having((e) => e.error, 'error', sessionExpiredMarker)),
    );
    expect(tokenStore.accessToken, isNull);
    expect(tokenStore.refreshToken, isNull);
  });

  test('a missing refresh token rejects with the session-expired marker without calling refresh', () async {
    final adapter = _ScriptedAdapter();
    final tokenStore = _FakeAuthTokenStore()..refreshToken = null;
    final dio = _buildDio(adapter, tokenStore);

    await expectLater(
      dio.get<dynamic>('/api/v1/customer/addresses'),
      throwsA(isA<DioException>().having((e) => e.error, 'error', sessionExpiredMarker)),
    );
    expect(adapter.refreshCallCount, 0);
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/core/network/auth_interceptor_test.dart`
Expected: FAIL — `auth_interceptor.dart` doesn't exist yet.

- [ ] **Step 3: Implement `AuthInterceptor`**

```dart
// apps/user/lib/core/network/auth_interceptor.dart
import 'package:dio/dio.dart';
import '../../features/user_auth/data/token_pair.dart';
import 'auth_token_store.dart';
import 'session_expired_marker.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required Dio dio, required AuthTokenStore tokenStore})
      : _dio = dio,
        _tokenStore = tokenStore;

  final Dio _dio;
  final AuthTokenStore _tokenStore;
  Future<TokenPair>? _refreshInFlight;

  static bool _needsAutoAuth(RequestOptions options) =>
      options.path.startsWith('/api/v1/customer/') && !options.path.contains('/customer/auth/');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (_needsAutoAuth(options) && options.headers['Authorization'] == null) {
      final token = await _tokenStore.readAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 || !_needsAutoAuth(options)) {
      handler.next(err);
      return;
    }

    try {
      final refreshed = await _refresh();
      options.headers['Authorization'] = 'Bearer ${refreshed.accessToken}';
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } catch (_) {
      await _tokenStore.clear();
      handler.reject(DioException(requestOptions: options, error: sessionExpiredMarker));
    }
  }

  Future<TokenPair> _refresh() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() => _refreshInFlight = null);
  }

  Future<TokenPair> _performRefresh() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null) {
      throw StateError('no refresh token stored');
    }
    final response = await _dio.post<dynamic>(
      '/api/v1/customer/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    final pair = TokenPair.fromJson(response.data as Map<String, dynamic>);
    await _tokenStore.saveTokenPair(accessToken: pair.accessToken, refreshToken: pair.refreshToken);
    return pair;
  }
}
```

- [ ] **Step 4: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/core/network/auth_interceptor_test.dart`
Expected: PASS (6 tests)

- [ ] **Step 5: Commit**

```bash
cd apps/user
git add lib/core/network/auth_interceptor.dart test/core/network/auth_interceptor_test.dart
git commit -m "feat: add the token-refresh auth interceptor for customer session requests"
```

---

### Task 3: Wire the interceptor into `apiClientProvider`

**Files:**
- Modify: `apps/user/lib/core/providers/network_providers.dart`
- Test: `apps/user/test/core/providers/network_providers_test.dart`

**Interfaces:**
- Consumes: `AuthInterceptor` (Task 2), `apiClientProvider`, `authTokenStoreProvider` (both already
  exist in this file).
- Produces: `apiClientProvider`'s `Dio` now carries the interceptor in production; no signature
  change to any existing provider.

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/core/providers/network_providers_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/auth_interceptor.dart';
import 'package:user_app/core/providers/network_providers.dart';

void main() {
  test('apiClientProvider attaches exactly one AuthInterceptor', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final client = container.read(apiClientProvider);

    expect(client.dio.interceptors.whereType<AuthInterceptor>().length, 1);
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/core/providers/network_providers_test.dart`
Expected: FAIL — no `AuthInterceptor` attached yet.

- [ ] **Step 3: Attach the interceptor in `network_providers.dart`**

Replace the `apiClientProvider` definition in `apps/user/lib/core/providers/network_providers.dart`
(keep every other provider in the file unchanged):

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/user_auth/data/user_auth_repository.dart';
import '../../features/user_auth/data/social_sign_in_service.dart';
import '../network/api_client.dart';
import '../network/auth_interceptor.dart';
import '../network/auth_token_store.dart';
import 'env_config_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final env = ref.watch(envConfigProvider);
  final client = ApiClient(baseUrl: env.apiBaseUrl);
  client.dio.interceptors.add(
    AuthInterceptor(dio: client.dio, tokenStore: ref.watch(authTokenStoreProvider)),
  );
  return client;
});

final authTokenStoreProvider = Provider<AuthTokenStore>((ref) {
  return AuthTokenStore();
});

final userAuthRepositoryProvider = Provider<UserAuthRepository>((ref) {
  return UserAuthRepository(ref.watch(apiClientProvider));
});

final socialSignInServiceProvider = Provider<SocialSignInService>((ref) {
  return SocialSignInService();
});
```

- [ ] **Step 4: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/core/providers/network_providers_test.dart`
Expected: PASS

- [ ] **Step 5: Run the full suite**

Run: `cd apps/user && flutter test`
Expected: PASS — the auth screens' tests override `apiClientProvider` indirectly through
`userAuthRepositoryProvider`/`authTokenStoreProvider` overrides in their `_wrap` helpers, so they
never construct a real `apiClientProvider` and are unaffected.

- [ ] **Step 6: Commit**

```bash
cd apps/user
git add lib/core/providers/network_providers.dart test/core/providers/network_providers_test.dart
git commit -m "feat: attach the auth interceptor to the shared ApiClient"
```

---

### Task 4: `AddressDto` and `AddressRepository`

**Files:**
- Create: `apps/user/lib/features/addresses/data/address_dto.dart`
- Create: `apps/user/lib/features/addresses/data/address_repository.dart`
- Modify: `apps/user/lib/core/providers/network_providers.dart`
- Test: `apps/user/test/features/addresses/data/address_repository_test.dart`

**Interfaces:**
- Consumes: `ApiClient` (Task 1's `get`/`post`/`put`/`delete`).
- Produces: `AddressDto` (fields: `id, label, latitude, longitude, landmark, deliveryNote,
  recipientName, recipientPhone, street, neighborhood, city, buildingDetails, isDefault,
  createdAt, updatedAt` — exact names/nullability mirroring
  `com.amansi.addressesgeo.interfaces.AddressResponse`). `AddressRepository` with `list()`,
  `get(String addressId)`, `create({...})`, `update({required String addressId, ...})`,
  `makeDefault(String addressId)`, `delete(String addressId)`. `addressRepositoryProvider`.

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/features/addresses/data/address_repository_test.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/features/addresses/data/address_repository.dart';

class _RecordingAdapter implements HttpClientAdapter {
  String? method;
  String? path;
  Object? data;
  Map<String, dynamic> nextResponse = const {};
  int nextStatusCode = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.path;
    data = options.data;
    return ResponseBody.fromString(
      jsonEncode(nextResponse),
      nextStatusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _address({bool isDefault = false}) => {
      'id': 'addr-1',
      'label': 'Home',
      'latitude': 12.6392,
      'longitude': -8.0029,
      'landmark': 'blue gate near Total station',
      'deliveryNote': null,
      'recipientName': 'Awa Traore',
      'recipientPhone': '+22370000000',
      'street': null,
      'neighborhood': null,
      'city': null,
      'buildingDetails': null,
      'isDefault': isDefault,
      'createdAt': '2026-09-27T12:00:00Z',
      'updatedAt': '2026-09-27T12:00:00Z',
    };

void main() {
  test('list GETs the addresses endpoint and maps every address', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = {'items': null}
      ..nextStatusCode = 200;
    adapter.nextResponse = <String, dynamic>{};
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = AddressRepository(client);

    adapter.nextResponse = <String, dynamic>{};
    final overridden = _RecordingAdapterList([_address(isDefault: true), _address()]);
    client.dio.httpClientAdapter = overridden;

    final addresses = await repository.list();

    expect(overridden.method, 'GET');
    expect(overridden.path, '/api/v1/customer/addresses');
    expect(addresses, hasLength(2));
    expect(addresses.first.label, 'Home');
    expect(addresses.first.recipientPhone, '+22370000000');
    expect(addresses.first.isDefault, isTrue);
  });

  test('create POSTs every field and returns the mapped address', () async {
    final adapter = _RecordingAdapter()..nextResponse = _address();
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = AddressRepository(client);

    final result = await repository.create(
      label: 'Home',
      latitude: 12.6392,
      longitude: -8.0029,
      landmark: 'blue gate near Total station',
      recipientName: 'Awa Traore',
      recipientPhone: '+22370000000',
    );

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/addresses');
    final body = adapter.data as Map<String, dynamic>;
    expect(body['label'], 'Home');
    expect(body['recipientName'], 'Awa Traore');
    expect(body.containsKey('deliveryNote'), isFalse);
    expect(result.id, 'addr-1');
  });

  test('update PUTs to the address id path', () async {
    final adapter = _RecordingAdapter()..nextResponse = _address();
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = AddressRepository(client);

    await repository.update(
      addressId: 'addr-1',
      label: 'Home',
      latitude: 12.6392,
      longitude: -8.0029,
      landmark: 'blue gate near Total station',
      recipientName: 'Awa Traore',
      recipientPhone: '+22370000000',
    );

    expect(adapter.method, 'PUT');
    expect(adapter.path, '/api/v1/customer/addresses/addr-1');
  });

  test('makeDefault POSTs to the default sub-path', () async {
    final adapter = _RecordingAdapter()..nextResponse = _address(isDefault: true);
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = AddressRepository(client);

    final result = await repository.makeDefault('addr-1');

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/addresses/addr-1/default');
    expect(result.isDefault, isTrue);
  });

  test('delete DELETEs the address id path', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = const {}
      ..nextStatusCode = 204;
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = AddressRepository(client);

    await repository.delete('addr-1');

    expect(adapter.method, 'DELETE');
    expect(adapter.path, '/api/v1/customer/addresses/addr-1');
  });
}

class _RecordingAdapterList implements HttpClientAdapter {
  _RecordingAdapterList(this.items);

  final List<Map<String, dynamic>> items;
  String? method;
  String? path;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.path;
    return ResponseBody.fromString(
      jsonEncode(items),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/features/addresses/data/address_repository_test.dart`
Expected: FAIL — `address_repository.dart` doesn't exist yet.

- [ ] **Step 3: Implement `AddressDto`**

```dart
// apps/user/lib/features/addresses/data/address_dto.dart
class AddressDto {
  const AddressDto({
    required this.id,
    required this.label,
    required this.latitude,
    required this.longitude,
    required this.landmark,
    this.deliveryNote,
    required this.recipientName,
    required this.recipientPhone,
    this.street,
    this.neighborhood,
    this.city,
    this.buildingDetails,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String label;
  final double latitude;
  final double longitude;
  final String landmark;
  final String? deliveryNote;
  final String recipientName;
  final String recipientPhone;
  final String? street;
  final String? neighborhood;
  final String? city;
  final String? buildingDetails;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory AddressDto.fromJson(Map<String, dynamic> json) => AddressDto(
        id: json['id'] as String,
        label: json['label'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        landmark: json['landmark'] as String,
        deliveryNote: json['deliveryNote'] as String?,
        recipientName: json['recipientName'] as String,
        recipientPhone: json['recipientPhone'] as String,
        street: json['street'] as String?,
        neighborhood: json['neighborhood'] as String?,
        city: json['city'] as String?,
        buildingDetails: json['buildingDetails'] as String?,
        isDefault: json['isDefault'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
```

- [ ] **Step 4: Implement `AddressRepository`**

```dart
// apps/user/lib/features/addresses/data/address_repository.dart
import '../../../core/network/api_client.dart';
import 'address_dto.dart';

class AddressRepository {
  AddressRepository(this._client);

  final ApiClient _client;
  static const _basePath = '/api/v1/customer/addresses';

  Future<List<AddressDto>> list() async {
    final response = await _client.get(_basePath);
    return (response.data as List)
        .map((json) => AddressDto.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<AddressDto> get(String addressId) async {
    final response = await _client.get('$_basePath/$addressId');
    return AddressDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AddressDto> create({
    required String label,
    required double latitude,
    required double longitude,
    required String landmark,
    String? deliveryNote,
    required String recipientName,
    required String recipientPhone,
    String? street,
    String? neighborhood,
    String? city,
    String? buildingDetails,
  }) async {
    final response = await _client.post(
      _basePath,
      data: _body(
        label: label,
        latitude: latitude,
        longitude: longitude,
        landmark: landmark,
        deliveryNote: deliveryNote,
        recipientName: recipientName,
        recipientPhone: recipientPhone,
        street: street,
        neighborhood: neighborhood,
        city: city,
        buildingDetails: buildingDetails,
      ),
    );
    return AddressDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AddressDto> update({
    required String addressId,
    required String label,
    required double latitude,
    required double longitude,
    required String landmark,
    String? deliveryNote,
    required String recipientName,
    required String recipientPhone,
    String? street,
    String? neighborhood,
    String? city,
    String? buildingDetails,
  }) async {
    final response = await _client.put(
      '$_basePath/$addressId',
      data: _body(
        label: label,
        latitude: latitude,
        longitude: longitude,
        landmark: landmark,
        deliveryNote: deliveryNote,
        recipientName: recipientName,
        recipientPhone: recipientPhone,
        street: street,
        neighborhood: neighborhood,
        city: city,
        buildingDetails: buildingDetails,
      ),
    );
    return AddressDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AddressDto> makeDefault(String addressId) async {
    final response = await _client.post('$_basePath/$addressId/default');
    return AddressDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String addressId) async {
    await _client.delete('$_basePath/$addressId');
  }

  Map<String, dynamic> _body({
    required String label,
    required double latitude,
    required double longitude,
    required String landmark,
    String? deliveryNote,
    required String recipientName,
    required String recipientPhone,
    String? street,
    String? neighborhood,
    String? city,
    String? buildingDetails,
  }) {
    return {
      'label': label,
      'latitude': latitude,
      'longitude': longitude,
      'landmark': landmark,
      if (deliveryNote != null) 'deliveryNote': deliveryNote,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      if (street != null) 'street': street,
      if (neighborhood != null) 'neighborhood': neighborhood,
      if (city != null) 'city': city,
      if (buildingDetails != null) 'buildingDetails': buildingDetails,
    };
  }
}
```

- [ ] **Step 5: Add `addressRepositoryProvider`**

In `apps/user/lib/core/providers/network_providers.dart`, add the import and provider (append,
don't remove anything):

```dart
import '../../features/addresses/data/address_repository.dart';
```

```dart
final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepository(ref.watch(apiClientProvider));
});
```

- [ ] **Step 6: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/features/addresses/data/address_repository_test.dart`
Expected: PASS (5 tests)

- [ ] **Step 7: Commit**

```bash
cd apps/user
git add lib/features/addresses/data/address_dto.dart lib/features/addresses/data/address_repository.dart \
  lib/core/providers/network_providers.dart test/features/addresses/data/address_repository_test.dart
git commit -m "feat: add AddressDto and AddressRepository over the addresses API"
```

---

### Task 5: `SelectedAddressStore` and `selectedAddressProvider`

**Files:**
- Create: `apps/user/lib/features/addresses/data/selected_address_store.dart`
- Create: `apps/user/lib/features/addresses/presentation/providers/address_list_provider.dart`
- Create: `apps/user/lib/features/addresses/presentation/providers/selected_address_provider.dart`
- Modify: `apps/user/lib/core/providers/network_providers.dart`
- Test: `apps/user/test/features/addresses/support/fakes.dart`
- Test: `apps/user/test/features/addresses/presentation/selected_address_provider_test.dart`

**Interfaces:**
- Consumes: `AddressRepository` (Task 4), `AddressDto`.
- Produces: `addressListProvider` (`AsyncNotifierProvider.autoDispose<AddressListNotifier,
  List<AddressDto>>`), `selectedAddressProvider`
  (`AsyncNotifierProvider.autoDispose<SelectedAddressNotifier, AddressDto?>`) with a `select(AddressDto
  address)` method, `selectedAddressStoreProvider`.

- [ ] **Step 1: Write the fakes future tasks and this task's tests share**

```dart
// apps/user/test/features/addresses/support/fakes.dart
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
    String? street,
    String? neighborhood,
    String? city,
    String? buildingDetails,
  }) async {
    if (createError != null) throw createError!;
    final created = onCreate?.call({
          'label': label,
          'latitude': latitude,
          'longitude': longitude,
          'landmark': landmark,
          'deliveryNote': deliveryNote,
          'recipientName': recipientName,
          'recipientPhone': recipientPhone,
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
    String? street,
    String? neighborhood,
    String? city,
    String? buildingDetails,
  }) async {
    if (updateError != null) throw updateError!;
    final existing = addresses.firstWhere((address) => address.id == addressId);
    final updated = onUpdate?.call(addressId, {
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
          street: street,
          neighborhood: neighborhood,
          city: city,
          buildingDetails: buildingDetails,
          isDefault: existing.isDefault,
        );
    addresses = [for (final a in addresses) if (a.id == addressId) updated else a];
    return updated;
  }

  @override
  Future<AddressDto> makeDefault(String addressId) async {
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
```

- [ ] **Step 2: Write the failing test for `selectedAddressProvider`**

```dart
// apps/user/test/features/addresses/presentation/selected_address_provider_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/address_list_provider.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';

import '../support/fakes.dart';

ProviderContainer _container(FakeAddressRepository repository, FakeSelectedAddressStore store) {
  final container = ProviderContainer(
    overrides: [
      addressRepositoryProvider.overrideWithValue(repository),
      selectedAddressStoreProvider.overrideWithValue(store),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('resolves to null when the customer has no saved addresses', () async {
    final container = _container(FakeAddressRepository(), FakeSelectedAddressStore());

    final selected = await container.read(selectedAddressProvider.future);

    expect(selected, isNull);
  });

  test('resolves to the default address when nothing is stored', () async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1'), buildAddress(id: 'a2', isDefault: true)];
    final container = _container(repository, FakeSelectedAddressStore());

    final selected = await container.read(selectedAddressProvider.future);

    expect(selected?.id, 'a2');
  });

  test('resolves to the stored address id when it still exists', () async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1'), buildAddress(id: 'a2', isDefault: true)];
    final container = _container(repository, FakeSelectedAddressStore()..stored = 'a1');

    final selected = await container.read(selectedAddressProvider.future);

    expect(selected?.id, 'a1');
  });

  test('falls back to the default when the stored address id no longer exists', () async {
    final repository = FakeAddressRepository()..addresses = [buildAddress(id: 'a2', isDefault: true)];
    final container = _container(repository, FakeSelectedAddressStore()..stored = 'deleted-address');

    final selected = await container.read(selectedAddressProvider.future);

    expect(selected?.id, 'a2');
  });

  test('select persists the choice and updates the state immediately', () async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1'), buildAddress(id: 'a2', isDefault: true)];
    final store = FakeSelectedAddressStore();
    final container = _container(repository, store);
    await container.read(selectedAddressProvider.future);

    await container.read(selectedAddressProvider.notifier).select(repository.addresses.first);

    expect(store.stored, 'a1');
    expect(container.read(selectedAddressProvider).value?.id, 'a1');
  });
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/features/addresses/presentation/selected_address_provider_test.dart`
Expected: FAIL — none of the new files exist yet.

- [ ] **Step 4: Implement `SelectedAddressStore`**

```dart
// apps/user/lib/features/addresses/data/selected_address_store.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class SelectedAddressStore {
  Future<String?> read();
  Future<void> save(String addressId);
  Future<void> clear();
}

class SecureSelectedAddressStore implements SelectedAddressStore {
  SecureSelectedAddressStore({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'amansi.customer.selectedAddressId';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> save(String addressId) => _storage.write(key: _key, value: addressId);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
```

- [ ] **Step 5: Implement `addressListProvider`**

```dart
// apps/user/lib/features/addresses/presentation/providers/address_list_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/address_dto.dart';

class AddressListNotifier extends AutoDisposeAsyncNotifier<List<AddressDto>> {
  @override
  Future<List<AddressDto>> build() {
    return ref.read(addressRepositoryProvider).list();
  }
}

final addressListProvider = AsyncNotifierProvider.autoDispose<AddressListNotifier, List<AddressDto>>(
  AddressListNotifier.new,
);
```

- [ ] **Step 6: Implement `selectedAddressProvider` and its store provider**

```dart
// apps/user/lib/features/addresses/presentation/providers/selected_address_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/address_dto.dart';
import '../../data/selected_address_store.dart';
import 'address_list_provider.dart';

final selectedAddressStoreProvider = Provider<SelectedAddressStore>((ref) {
  return SecureSelectedAddressStore();
});

class SelectedAddressNotifier extends AutoDisposeAsyncNotifier<AddressDto?> {
  @override
  Future<AddressDto?> build() async {
    final addresses = await ref.watch(addressListProvider.future);
    if (addresses.isEmpty) {
      return null;
    }

    final storedId = await ref.read(selectedAddressStoreProvider).read();
    if (storedId != null) {
      for (final address in addresses) {
        if (address.id == storedId) {
          return address;
        }
      }
    }

    for (final address in addresses) {
      if (address.isDefault) {
        return address;
      }
    }
    return addresses.first;
  }

  Future<void> select(AddressDto address) async {
    await ref.read(selectedAddressStoreProvider).save(address.id);
    state = AsyncData(address);
  }
}

final selectedAddressProvider = AsyncNotifierProvider.autoDispose<SelectedAddressNotifier, AddressDto?>(
  SelectedAddressNotifier.new,
);
```

- [ ] **Step 7: Add `addressRepositoryProvider` override target import (already present from Task
      4) and confirm `network_providers.dart` needs no further change** — `selectedAddressStoreProvider`
      lives in the feature's own provider file (Task 5), matching how `authNotifierProvider` lives in
      `user_auth/presentation/providers/` rather than the central file. No edit to
      `network_providers.dart` is needed in this task.

- [ ] **Step 8: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/features/addresses/presentation/selected_address_provider_test.dart`
Expected: PASS (5 tests)

- [ ] **Step 9: Commit**

```bash
cd apps/user
git add lib/features/addresses/data/selected_address_store.dart \
  lib/features/addresses/presentation/providers/address_list_provider.dart \
  lib/features/addresses/presentation/providers/selected_address_provider.dart \
  test/features/addresses/support/fakes.dart \
  test/features/addresses/presentation/selected_address_provider_test.dart
git commit -m "feat: add the address list provider and the selected-address provider"
```

---

### Task 6: `LocationService` (permission/GPS wrapper over `geolocator`)

**Files:**
- Create: `apps/user/lib/features/addresses/data/location_service.dart`
- Test: `apps/user/test/features/addresses/data/location_service_test.dart`

**Interfaces:**
- Produces: `LocationPermissionStatus` (`notRequested, granted, denied, deniedForever`), `LatLng`
  (`latitude`, `longitude`), `LocationService` (abstract: `checkPermission()`,
  `requestPermission()`, `isLocationServiceEnabled()`, `currentPosition()`, `openAppSettings()`),
  `GeolocatorLocationService` (the real implementation). `locationServiceProvider`. Task 9
  (`AddressMapPicker`) consumes this abstraction so its own tests can inject a fake instead of
  driving the real OS location stack.

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/features/addresses/data/location_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:user_app/features/addresses/data/location_service.dart';

void main() {
  test('LatLng exposes the coordinates it was built with', () {
    const point = LatLng(latitude: 12.6392, longitude: -8.0029);

    expect(point.latitude, 12.6392);
    expect(point.longitude, -8.0029);
  });

  test('GeolocatorLocationService maps every geolocator permission to LocationPermissionStatus', () {
    final service = GeolocatorLocationService();

    expect(service.mapPermissionForTest(LocationPermission.always), LocationPermissionStatus.granted);
    expect(service.mapPermissionForTest(LocationPermission.whileInUse), LocationPermissionStatus.granted);
    expect(service.mapPermissionForTest(LocationPermission.denied), LocationPermissionStatus.denied);
    expect(service.mapPermissionForTest(LocationPermission.deniedForever), LocationPermissionStatus.deniedForever);
    expect(service.mapPermissionForTest(LocationPermission.unableToDetermine), LocationPermissionStatus.notRequested);
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/features/addresses/data/location_service_test.dart`
Expected: FAIL — `location_service.dart` doesn't exist yet.

- [ ] **Step 3: Implement `LocationService`**

```dart
// apps/user/lib/features/addresses/data/location_service.dart
import 'package:geolocator/geolocator.dart';

enum LocationPermissionStatus { notRequested, granted, denied, deniedForever }

class LatLng {
  const LatLng({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

abstract class LocationService {
  Future<LocationPermissionStatus> checkPermission();
  Future<LocationPermissionStatus> requestPermission();
  Future<bool> isLocationServiceEnabled();
  Future<LatLng> currentPosition();
  Future<void> openAppSettings();
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationPermissionStatus> checkPermission() async {
    return _mapPermission(await Geolocator.checkPermission());
  }

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    return _mapPermission(await Geolocator.requestPermission());
  }

  @override
  Future<bool> isLocationServiceEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<LatLng> currentPosition() async {
    final position = await Geolocator.getCurrentPosition();
    return LatLng(latitude: position.latitude, longitude: position.longitude);
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  LocationPermissionStatus _mapPermission(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return LocationPermissionStatus.granted;
      case LocationPermission.denied:
        return LocationPermissionStatus.denied;
      case LocationPermission.deniedForever:
        return LocationPermissionStatus.deniedForever;
      case LocationPermission.unableToDetermine:
        return LocationPermissionStatus.notRequested;
    }
  }

  LocationPermissionStatus mapPermissionForTest(LocationPermission permission) => _mapPermission(permission);
}
```

- [ ] **Step 4: Add `locationServiceProvider`**

Append to `apps/user/lib/core/providers/network_providers.dart`:

```dart
import '../../features/addresses/data/location_service.dart';
```

```dart
final locationServiceProvider = Provider<LocationService>((ref) {
  return GeolocatorLocationService();
});
```

- [ ] **Step 5: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/features/addresses/data/location_service_test.dart`
Expected: PASS (2 tests)

- [ ] **Step 6: Commit**

```bash
cd apps/user
git add lib/features/addresses/data/location_service.dart lib/core/providers/network_providers.dart \
  test/features/addresses/data/location_service_test.dart
git commit -m "feat: add LocationService wrapping geolocator permission states"
```

---

### Task 7: `PlaceAutocompleteService`

**Files:**
- Create: `apps/user/lib/features/addresses/data/place_autocomplete_service.dart`
- Modify: `apps/user/lib/core/config/env_config.dart`
- Modify: `apps/user/lib/core/providers/network_providers.dart`
- Test: `apps/user/test/features/addresses/data/place_autocomplete_service_test.dart`

**Interfaces:**
- Produces: `PlacePrediction` (`placeId`, `description`), `ResolvedPlace` (`latitude`, `longitude`,
  `street`, `neighborhood`, `city`), `PlaceLookupException`, `PlaceAutocompleteService` with
  `suggest(String query, {required double biasLatitude, required double biasLongitude})` and
  `details(String placeId)`. `EnvConfig.placesApiKey`. `placeAutocompleteServiceProvider`.

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/features/addresses/data/place_autocomplete_service_test.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/addresses/data/place_autocomplete_service.dart';

class _FixedAdapter implements HttpClientAdapter {
  _FixedAdapter(this.body, {this.statusCode = 200});

  final Map<String, dynamic> body;
  final int statusCode;
  String? lastPath;
  Map<String, dynamic>? lastHeaders;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastPath = options.path;
    lastHeaders = options.headers;
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('suggest returns an empty list for a blank query without calling the API', () async {
    final adapter = _FixedAdapter(const {'suggestions': []});
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', dio: dio);

    final results = await service.suggest('   ', biasLatitude: 12.6, biasLongitude: -8.0);

    expect(results, isEmpty);
    expect(adapter.lastPath, isNull);
  });

  test('suggest sends the API key header and maps predictions', () async {
    final adapter = _FixedAdapter({
      'suggestions': [
        {
          'placePrediction': {
            'placeId': 'place-1',
            'text': {'text': 'ACI 2000, Bamako'},
          },
        },
      ],
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', dio: dio);

    final results = await service.suggest('ACI', biasLatitude: 12.6, biasLongitude: -8.0);

    expect(adapter.lastPath, '/places:autocomplete');
    expect(adapter.lastHeaders?['X-Goog-Api-Key'], 'test-key');
    expect(results, hasLength(1));
    expect(results.first.placeId, 'place-1');
    expect(results.first.description, 'ACI 2000, Bamako');
  });

  test('details resolves coordinates and address components', () async {
    final adapter = _FixedAdapter({
      'location': {'latitude': 12.65, 'longitude': -8.01},
      'addressComponents': [
        {
          'longText': 'Rue 123',
          'types': ['route'],
        },
        {
          'longText': 'ACI 2000',
          'types': ['sublocality'],
        },
        {
          'longText': 'Bamako',
          'types': ['locality'],
        },
      ],
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', dio: dio);

    final resolved = await service.details('place-1');

    expect(resolved.latitude, 12.65);
    expect(resolved.longitude, -8.01);
    expect(resolved.street, 'Rue 123');
    expect(resolved.neighborhood, 'ACI 2000');
    expect(resolved.city, 'Bamako');
  });

  test('a failing request throws PlaceLookupException', () async {
    final adapter = _FixedAdapter(const {'error': 'boom'}, statusCode: 500);
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', dio: dio);

    await expectLater(
      service.suggest('ACI', biasLatitude: 12.6, biasLongitude: -8.0),
      throwsA(isA<PlaceLookupException>()),
    );
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/features/addresses/data/place_autocomplete_service_test.dart`
Expected: FAIL — `place_autocomplete_service.dart` doesn't exist yet.

- [ ] **Step 3: Implement `PlaceAutocompleteService`**

```dart
// apps/user/lib/features/addresses/data/place_autocomplete_service.dart
import 'package:dio/dio.dart';

class PlacePrediction {
  const PlacePrediction({required this.placeId, required this.description});

  final String placeId;
  final String description;
}

class ResolvedPlace {
  const ResolvedPlace({
    required this.latitude,
    required this.longitude,
    this.street,
    this.neighborhood,
    this.city,
  });

  final double latitude;
  final double longitude;
  final String? street;
  final String? neighborhood;
  final String? city;
}

class PlaceLookupException implements Exception {
  const PlaceLookupException(this.message);

  final String message;

  @override
  String toString() => 'PlaceLookupException($message)';
}

class PlaceAutocompleteService {
  PlaceAutocompleteService({required String apiKey, Dio? dio})
      : _apiKey = apiKey,
        _dio = dio ?? Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'));

  final String _apiKey;
  final Dio _dio;

  Future<List<PlacePrediction>> suggest(
    String query, {
    required double biasLatitude,
    required double biasLongitude,
  }) async {
    if (query.trim().isEmpty) {
      return const [];
    }
    try {
      final response = await _dio.post<dynamic>(
        '/places:autocomplete',
        options: Options(headers: {'X-Goog-Api-Key': _apiKey}),
        data: {
          'input': query,
          'locationBias': {
            'circle': {
              'center': {'latitude': biasLatitude, 'longitude': biasLongitude},
              'radius': 20000.0,
            },
          },
        },
      );
      final suggestions = (response.data['suggestions'] as List?) ?? const [];
      return suggestions.map((entry) {
        final prediction = (entry as Map<String, dynamic>)['placePrediction'] as Map<String, dynamic>;
        final text = prediction['text'] as Map<String, dynamic>;
        return PlacePrediction(placeId: prediction['placeId'] as String, description: text['text'] as String);
      }).toList();
    } on DioException catch (error) {
      throw PlaceLookupException(error.message ?? 'places autocomplete failed');
    }
  }

  Future<ResolvedPlace> details(String placeId) async {
    try {
      final response = await _dio.get<dynamic>(
        '/places/$placeId',
        options: Options(headers: {
          'X-Goog-Api-Key': _apiKey,
          'X-Goog-FieldMask': 'location,addressComponents',
        }),
      );
      final data = response.data as Map<String, dynamic>;
      final location = data['location'] as Map<String, dynamic>;
      final components = (data['addressComponents'] as List?) ?? const [];

      String? componentOfType(String type) {
        for (final entry in components) {
          final component = entry as Map<String, dynamic>;
          final types = (component['types'] as List).cast<String>();
          if (types.contains(type)) {
            return component['longText'] as String;
          }
        }
        return null;
      }

      return ResolvedPlace(
        latitude: (location['latitude'] as num).toDouble(),
        longitude: (location['longitude'] as num).toDouble(),
        street: componentOfType('route'),
        neighborhood: componentOfType('sublocality') ?? componentOfType('neighborhood'),
        city: componentOfType('locality'),
      );
    } on DioException catch (error) {
      throw PlaceLookupException(error.message ?? 'place details failed');
    }
  }
}
```

- [ ] **Step 4: Add `EnvConfig.placesApiKey`**

Replace `apps/user/lib/core/config/env_config.dart`:

```dart
class EnvConfig {
  const EnvConfig({required this.apiBaseUrl, required this.environment, required this.placesApiKey});

  final String apiBaseUrl;
  final String environment;
  final String placesApiKey;

  factory EnvConfig.fromDartDefines() {
    return EnvConfig(
      apiBaseUrl: const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://192.168.1.72:8080'),
      environment: const String.fromEnvironment('ENVIRONMENT', defaultValue: 'development'),
      placesApiKey: const String.fromEnvironment(
        'PLACES_API_KEY',
        defaultValue: 'AIzaSyDbBmzf4ArFhyzopkJb46iwRkdAo_B5MCg',
      ),
    );
  }
}
```

The default value matches the Android `AndroidManifest.xml` Maps key already in the repository
(`apps/user/android/app/src/main/AndroidManifest.xml`) so it works out of the box in development;
`--dart-define=PLACES_API_KEY=...` overrides it per environment.

- [ ] **Step 5: Fix `env_config_test.dart` for the new required field**

Read `apps/user/test/core/config/env_config_test.dart` first; add `placesApiKey:` to every direct
`EnvConfig(...)` construction found there, using any non-empty string (the exact value does not
matter to those tests).

- [ ] **Step 6: Add `placeAutocompleteServiceProvider`**

Append to `apps/user/lib/core/providers/network_providers.dart`:

```dart
import '../../features/addresses/data/place_autocomplete_service.dart';
```

```dart
final placeAutocompleteServiceProvider = Provider<PlaceAutocompleteService>((ref) {
  final env = ref.watch(envConfigProvider);
  return PlaceAutocompleteService(apiKey: env.placesApiKey);
});
```

- [ ] **Step 7: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/features/addresses/data/place_autocomplete_service_test.dart`
Expected: PASS (4 tests)

- [ ] **Step 8: Run the full suite**

Run: `cd apps/user && flutter test`
Expected: PASS — confirms Step 5's fix to `env_config_test.dart` was correct.

- [ ] **Step 9: Commit**

```bash
cd apps/user
git add lib/features/addresses/data/place_autocomplete_service.dart lib/core/config/env_config.dart \
  lib/core/providers/network_providers.dart test/core/config/env_config_test.dart \
  test/features/addresses/data/place_autocomplete_service_test.dart
git commit -m "feat: add PlaceAutocompleteService over the Places API (New)"
```

---

### Task 8: `AddressLabelBadge` and `AddressListTile`

**Files:**
- Create: `apps/user/lib/features/addresses/presentation/widgets/address_label_badge.dart`
- Create: `apps/user/lib/features/addresses/presentation/widgets/address_list_tile.dart`
- Modify: `apps/user/lib/l10n/app_fr.arb`, `apps/user/lib/l10n/app_en.arb`
- Test: `apps/user/test/features/addresses/address_list_tile_test.dart`

**Interfaces:**
- Consumes: `AddressDto` (Task 4).
- Produces: `AddressLabel` (`home, office, custom` — derived from `AddressDto.label` by exact,
  case-insensitive match against the localized "Home"/"Office" strings, `custom` otherwise),
  `AddressLabelBadge`, `AddressListTile(address: AddressDto, onEdit: VoidCallback, onDelete:
  VoidCallback, onMakeDefault: VoidCallback?, onDeliverHere: VoidCallback)` — `onMakeDefault` is
  `null` when `address.isDefault` is already `true`, which Task 9 uses to omit that action from
  the menu.

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/features/addresses/address_list_tile_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/addresses/presentation/widgets/address_list_tile.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('shows the recipient name, landmark and a default badge when default', (tester) async {
    final address = buildAddress(recipientName: 'Awa Traore', landmark: 'blue gate', isDefault: true);

    await tester.pumpWidget(_wrap(AddressListTile(
      address: address,
      onEdit: () {},
      onDelete: () {},
      onMakeDefault: null,
      onDeliverHere: () {},
    )));

    expect(find.text('Awa Traore'), findsOneWidget);
    expect(find.textContaining('blue gate'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
  });

  testWidgets('tapping edit, delete, make default and deliver here call their callbacks', (tester) async {
    var edited = false;
    var deleted = false;
    var madeDefault = false;
    var deliveredHere = false;
    final address = buildAddress(isDefault: false);

    await tester.pumpWidget(_wrap(AddressListTile(
      address: address,
      onEdit: () => edited = true,
      onDelete: () => deleted = true,
      onMakeDefault: () => madeDefault = true,
      onDeliverHere: () => deliveredHere = true,
    )));

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(edited, isTrue);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make default'));
    await tester.pumpAndSettle();
    expect(madeDefault, isTrue);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(deleted, isTrue);

    await tester.tap(find.text('Deliver here'));
    await tester.pumpAndSettle();
    expect(deliveredHere, isTrue);
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/features/addresses/address_list_tile_test.dart`
Expected: FAIL — none of these files exist yet (`support/fakes.dart` already exists from Task 5).

- [ ] **Step 3: Add the new l10n strings**

`apps/user/lib/l10n/app_fr.arb`:

```json
"defaultAddressBadge": "Par défaut",
"editAction": "Modifier",
"deleteAction": "Supprimer",
"makeDefaultAction": "Définir par défaut",
"deliverHereAction": "Livrer ici",
"labelHome": "Maison",
"labelOffice": "Bureau",
"labelCustom": "Autre"
```

`apps/user/lib/l10n/app_en.arb`:

```json
"defaultAddressBadge": "Default",
"editAction": "Edit",
"deleteAction": "Delete",
"makeDefaultAction": "Make default",
"deliverHereAction": "Deliver here",
"labelHome": "Home",
"labelOffice": "Office",
"labelCustom": "Custom"
```

- [ ] **Step 4: Implement `AddressLabelBadge`**

```dart
// apps/user/lib/features/addresses/presentation/widgets/address_label_badge.dart
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

enum AddressLabel { home, office, custom }

AddressLabel addressLabelOf(BuildContext context, String label) {
  final l10n = AppLocalizations.of(context);
  if (label.toLowerCase() == l10n.labelHome.toLowerCase()) return AddressLabel.home;
  if (label.toLowerCase() == l10n.labelOffice.toLowerCase()) return AddressLabel.office;
  return AddressLabel.custom;
}

class AddressLabelBadge extends StatelessWidget {
  const AddressLabelBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final kind = addressLabelOf(context, label);
    final icon = switch (kind) {
      AddressLabel.home => Icons.home_outlined,
      AddressLabel.office => Icons.business_outlined,
      AddressLabel.custom => Icons.place_outlined,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
```

- [ ] **Step 5: Implement `AddressListTile`**

```dart
// apps/user/lib/features/addresses/presentation/widgets/address_list_tile.dart
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/address_dto.dart';
import 'address_label_badge.dart';

class AddressListTile extends StatelessWidget {
  const AddressListTile({
    super.key,
    required this.address,
    required this.onEdit,
    required this.onDelete,
    required this.onMakeDefault,
    required this.onDeliverHere,
  });

  final AddressDto address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onMakeDefault;
  final VoidCallback onDeliverHere;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      title: Row(
        children: [
          AddressLabelBadge(label: address.label),
          if (address.isDefault) ...[
            const SizedBox(width: 8),
            Chip(label: Text(l10n.defaultAddressBadge), visualDensity: VisualDensity.compact),
          ],
        ],
      ),
      subtitle: Text('${address.recipientName} — ${address.landmark}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(onPressed: onDeliverHere, child: Text(l10n.deliverHereAction)),
          PopupMenuButton<VoidCallback>(
            onSelected: (action) => action(),
            itemBuilder: (context) => [
              PopupMenuItem(value: onEdit, child: Text(l10n.editAction)),
              if (onMakeDefault != null) PopupMenuItem(value: onMakeDefault, child: Text(l10n.makeDefaultAction)),
              PopupMenuItem(value: onDelete, child: Text(l10n.deleteAction)),
            ],
          ),
        ],
      ),
    );
  }
}
```

`PopupMenuButton<VoidCallback>` uses the default `Icons.more_vert` icon Flutter's `PopupMenuButton`
already shows when no `icon` is supplied, matching the test's `find.byIcon(Icons.more_vert)`.

- [ ] **Step 6: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/features/addresses/address_list_tile_test.dart`
Expected: PASS (2 tests)

- [ ] **Step 7: Commit**

```bash
cd apps/user
git add lib/features/addresses/presentation/widgets/address_label_badge.dart \
  lib/features/addresses/presentation/widgets/address_list_tile.dart \
  lib/l10n/app_fr.arb lib/l10n/app_en.arb \
  test/features/addresses/address_list_tile_test.dart
git commit -m "feat: add AddressLabelBadge and AddressListTile"
```

---

### Task 9: `AddressListScreen`

**Files:**
- Create: `apps/user/lib/features/addresses/presentation/screens/address_list_screen.dart`
- Modify: `apps/user/lib/l10n/app_fr.arb`, `apps/user/lib/l10n/app_en.arb`
- Test: `apps/user/test/features/addresses/address_list_screen_test.dart`

**Interfaces:**
- Consumes: `addressListProvider`, `selectedAddressProvider` (Task 5), `AddressRepository` (Task
  4, via `addressRepositoryProvider`), `AddressListTile` (Task 8), `ShimmerListView`
  (`amansi_design_system`, already exists), `showAmansiConfirmationDialog`
  (`amansi_design_system`, already exists), `localizeApiError` (already exists).
- Produces: `AddressListScreen` — a `ConsumerWidget`, no constructor parameters. Task 11 navigates
  to it; Task 10's `AddressFormScreen` is pushed from here for both create and edit.

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/features/addresses/address_list_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/addresses/presentation/screens/address_form_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';

Widget _wrap(FakeAddressRepository repository, {FakeSelectedAddressStore? store}) {
  return ProviderScope(
    overrides: [
      addressRepositoryProvider.overrideWithValue(repository),
      selectedAddressStoreProvider.overrideWithValue(store ?? FakeSelectedAddressStore()),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AddressListScreen(),
    ),
  );
}

void main() {
  testWidgets('shows the empty state with no saved addresses', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    expect(find.text('No saved addresses yet'), findsOneWidget);
  });

  testWidgets('shows an error banner when the list fails to load', (tester) async {
    final repository = FakeAddressRepository()
      ..listError = const ApiException(kind: ApiErrorKind.network);
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.textContaining('connect'), findsOneWidget);
  });

  testWidgets('lists every saved address, default first', (tester) async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary'), buildAddress(id: 'a2', recipientName: 'Awa', isDefault: true)];
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    expect(find.textContaining('Bakary'), findsOneWidget);
    expect(find.textContaining('Awa'), findsOneWidget);
  });

  testWidgets('deleting an address confirms then removes it from the list', (tester) async {
    final repository = FakeAddressRepository()..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary')];
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(repository.lastDeletedId, 'a1');
    expect(find.textContaining('Bakary'), findsNothing);
  });

  testWidgets('deliver here selects the address', (tester) async {
    final store = FakeSelectedAddressStore();
    final repository = FakeAddressRepository()..addresses = [buildAddress(id: 'a1')];
    await tester.pumpWidget(_wrap(repository, store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Deliver here'));
    await tester.pumpAndSettle();

    expect(store.stored, 'a1');
  });

  testWidgets('tapping add address navigates to the create form', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add address'));
    await tester.pumpAndSettle();

    expect(find.byType(AddressFormScreen), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/features/addresses/address_list_screen_test.dart`
Expected: FAIL — `address_list_screen.dart` and `address_form_screen.dart` don't exist yet.

- [ ] **Step 3: Add the remaining l10n strings this screen needs**

`apps/user/lib/l10n/app_fr.arb`:

```json
"myAddressesTitle": "Mes adresses",
"noSavedAddressesYet": "Aucune adresse enregistrée",
"addAddressAction": "Ajouter une adresse",
"deleteAddressConfirmTitle": "Supprimer cette adresse ?",
"deleteAddressConfirmContent": "Cette action est irréversible.",
"cancelAction": "Annuler"
```

`apps/user/lib/l10n/app_en.arb`:

```json
"myAddressesTitle": "My addresses",
"noSavedAddressesYet": "No saved addresses yet",
"addAddressAction": "Add address",
"deleteAddressConfirmTitle": "Delete this address?",
"deleteAddressConfirmContent": "This cannot be undone.",
"cancelAction": "Cancel"
```

- [ ] **Step 4: Implement a minimal placeholder `AddressFormScreen`**

Task 11 replaces this with the full screen; this task only needs a pushable placeholder so
`AddressListScreen`'s navigation is testable now:

```dart
// apps/user/lib/features/addresses/presentation/screens/address_form_screen.dart
import 'package:flutter/material.dart';
import '../../data/address_dto.dart';

class AddressFormScreen extends StatelessWidget {
  const AddressFormScreen({super.key, this.existing});

  final AddressDto? existing;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SizedBox.shrink());
  }
}
```

- [ ] **Step 5: Implement `AddressListScreen`**

```dart
// apps/user/lib/features/addresses/presentation/screens/address_list_screen.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/address_list_provider.dart';
import '../providers/selected_address_provider.dart';
import '../widgets/address_list_tile.dart';
import 'address_form_screen.dart';

class AddressListScreen extends ConsumerWidget {
  const AddressListScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, String addressId) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.deleteAddressConfirmTitle,
      content: l10n.deleteAddressConfirmContent,
      confirmText: l10n.deleteAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(addressRepositoryProvider).delete(addressId);
    ref.invalidate(addressListProvider);
  }

  Future<void> _makeDefault(WidgetRef ref, String addressId) async {
    await ref.read(addressRepositoryProvider).makeDefault(addressId);
    ref.invalidate(addressListProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final addressesAsync = ref.watch(addressListProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myAddressesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AddressFormScreen()),
        ),
        label: Text(l10n.addAddressAction),
        icon: const Icon(Icons.add),
      ),
      body: addressesAsync.when(
        loading: () => const ShimmerListView(itemCount: 4),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 8),
              Text(error is Exception ? localizeApiError(context, error as dynamic) : l10n.errorGeneric),
            ],
          ),
        ),
        data: (addresses) {
          if (addresses.isEmpty) {
            return Center(child: Text(l10n.noSavedAddressesYet));
          }
          return ListView.builder(
            itemCount: addresses.length,
            itemBuilder: (context, index) {
              final address = addresses[index];
              return AddressListTile(
                address: address,
                onEdit: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => AddressFormScreen(existing: address)),
                ),
                onDelete: () => _delete(context, ref, address.id),
                onMakeDefault: address.isDefault ? null : () => _makeDefault(ref, address.id),
                onDeliverHere: () => ref.read(selectedAddressProvider.notifier).select(address),
              );
            },
          );
        },
      ),
    );
  }
}
```

`error is Exception ? localizeApiError(context, error as dynamic) : l10n.errorGeneric` is
deliberately defensive: `addressListProvider`'s `AsyncError` carries whatever
`AddressRepository.list()` threw, which is always an `ApiException` in production, but the cast
avoids a hard crash if a future change throws something else — replace `as dynamic` with a direct
`error as ApiException` once this is the only error type ever thrown here, which Step 6 verifies.

- [ ] **Step 6: Tighten the error branch now that the type is known**

Since `AddressRepository`'s only failure path is `ApiClient`'s `ApiException`, replace the error
branch's body with a direct cast instead of the defensive `dynamic`:

```dart
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 8),
              Text(localizeApiError(context, error as ApiException)),
            ],
          ),
        ),
```

Add `import '../../../../core/network/api_exception.dart';` to the top of the file for `ApiException`.

- [ ] **Step 7: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/features/addresses/address_list_screen_test.dart`
Expected: PASS (6 tests)

- [ ] **Step 8: Commit**

```bash
cd apps/user
git add lib/features/addresses/presentation/screens/address_list_screen.dart \
  lib/features/addresses/presentation/screens/address_form_screen.dart \
  lib/l10n/app_fr.arb lib/l10n/app_en.arb \
  test/features/addresses/address_list_screen_test.dart
git commit -m "feat: add AddressListScreen with empty, error, and populated states"
```

---

### Task 10: `AddressMapPicker`

**Files:**
- Create: `apps/user/lib/features/addresses/presentation/widgets/address_map_picker.dart`
- Modify: `apps/user/lib/l10n/app_fr.arb`, `apps/user/lib/l10n/app_en.arb`
- Test: `apps/user/test/features/addresses/address_map_picker_test.dart`

**Interfaces:**
- Consumes: `LocationService` (Task 6), `PlaceAutocompleteService`, `PlacePrediction`,
  `ResolvedPlace` (Task 7).
- Produces: `PickedLocation` (`latitude, longitude, street, neighborhood, city`).
  `AddressMapPicker({required LatLng initial, required ValueChanged<PickedLocation> onPicked,
  LocationService? locationService, PlaceAutocompleteService? placeService, Widget Function(LatLng
  center, ValueChanged<LatLng> onPinMoved)? mapBuilder})` — `mapBuilder` defaults to a real
  `GoogleMap`; tests override it with a lightweight stand-in so the suite never depends on the
  platform-channel-backed map rendering. Task 11 (`AddressFormScreen`) consumes `onPicked` to fill
  its form fields.

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/features/addresses/address_map_picker_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/addresses/data/location_service.dart';
import 'package:user_app/features/addresses/data/place_autocomplete_service.dart';
import 'package:user_app/features/addresses/presentation/widgets/address_map_picker.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

class _FakeLocationService implements LocationService {
  LocationPermissionStatus permission = LocationPermissionStatus.notRequested;
  bool serviceEnabled = true;
  bool positionThrows = false;
  LatLng position = const LatLng(latitude: 12.6392, longitude: -8.0029);

  @override
  Future<LocationPermissionStatus> checkPermission() async => permission;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    permission = LocationPermissionStatus.granted;
    return permission;
  }

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LatLng> currentPosition() async {
    if (positionThrows) {
      throw StateError('location unavailable');
    }
    return position;
  }

  @override
  Future<void> openAppSettings() async {}
}

class _FakePlaceAutocompleteService implements PlaceAutocompleteService {
  List<PlacePrediction> predictions = const [];
  ResolvedPlace resolved = const ResolvedPlace(latitude: 12.7, longitude: -8.1, street: 'Rue 1');

  @override
  Future<List<PlacePrediction>> suggest(String query, {required double biasLatitude, required double biasLongitude}) async {
    return predictions;
  }

  @override
  Future<ResolvedPlace> details(String placeId) async => resolved;
}

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('shows the permission-not-requested prompt and requests on tap', (tester) async {
    final locationService = _FakeLocationService();
    await tester.pumpWidget(_wrap(AddressMapPicker(
      initial: const LatLng(latitude: 12.6, longitude: -8.0),
      onPicked: (_) {},
      locationService: locationService,
      placeService: _FakePlaceAutocompleteService(),
      mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
    )));
    await tester.pumpAndSettle();

    expect(find.text('Amansi uses your location to find you faster.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(locationService.permission, LocationPermissionStatus.granted);
  });

  testWidgets('shows the GPS-disabled message when location services are off', (tester) async {
    final locationService = _FakeLocationService()
      ..permission = LocationPermissionStatus.granted
      ..serviceEnabled = false;
    await tester.pumpWidget(_wrap(AddressMapPicker(
      initial: const LatLng(latitude: 12.6, longitude: -8.0),
      onPicked: (_) {},
      locationService: locationService,
      placeService: _FakePlaceAutocompleteService(),
      mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
    )));
    await tester.pumpAndSettle();

    expect(find.text('GPS is turned off.'), findsOneWidget);
  });

  testWidgets('shows the open-settings action when permission is denied forever', (tester) async {
    final locationService = _FakeLocationService()..permission = LocationPermissionStatus.deniedForever;
    await tester.pumpWidget(_wrap(AddressMapPicker(
      initial: const LatLng(latitude: 12.6, longitude: -8.0),
      onPicked: (_) {},
      locationService: locationService,
      placeService: _FakePlaceAutocompleteService(),
      mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
    )));
    await tester.pumpAndSettle();

    expect(find.text('Open settings'), findsOneWidget);
  });

  testWidgets('renders the map when permission is granted and GPS is on', (tester) async {
    final locationService = _FakeLocationService()..permission = LocationPermissionStatus.granted;
    await tester.pumpWidget(_wrap(AddressMapPicker(
      initial: const LatLng(latitude: 12.6, longitude: -8.0),
      onPicked: (_) {},
      locationService: locationService,
      placeService: _FakePlaceAutocompleteService(),
      mapBuilder: (center, onPinMoved) => Text('map:${center.latitude},${center.longitude}'),
    )));
    await tester.pumpAndSettle();

    expect(find.textContaining('map:12.6392,-8.0029'), findsOneWidget);
  });

  testWidgets('shows the location-unavailable message and a retry when resolving GPS fails', (tester) async {
    final locationService = _FakeLocationService()
      ..permission = LocationPermissionStatus.granted
      ..positionThrows = true;
    await tester.pumpWidget(_wrap(AddressMapPicker(
      initial: const LatLng(latitude: 12.6, longitude: -8.0),
      onPicked: (_) {},
      locationService: locationService,
      placeService: _FakePlaceAutocompleteService(),
      mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
    )));
    await tester.pumpAndSettle();

    expect(find.text('Location unavailable.'), findsOneWidget);

    locationService.positionThrows = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Location unavailable.'), findsNothing);
  });

  testWidgets('typing a search query shows predictions and selecting one calls onPicked', (tester) async {
    PickedLocation? picked;
    final locationService = _FakeLocationService()..permission = LocationPermissionStatus.granted;
    final placeService = _FakePlaceAutocompleteService()
      ..predictions = const [PlacePrediction(placeId: 'p1', description: 'ACI 2000, Bamako')];
    await tester.pumpWidget(_wrap(AddressMapPicker(
      initial: const LatLng(latitude: 12.6, longitude: -8.0),
      onPicked: (value) => picked = value,
      locationService: locationService,
      placeService: placeService,
      mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
    )));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ACI');
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('ACI 2000, Bamako'), findsOneWidget);

    await tester.tap(find.text('ACI 2000, Bamako'));
    await tester.pumpAndSettle();

    expect(picked?.latitude, 12.7);
    expect(picked?.street, 'Rue 1');
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/features/addresses/address_map_picker_test.dart`
Expected: FAIL — `address_map_picker.dart` doesn't exist yet.

- [ ] **Step 3: Add the l10n strings this widget needs**

`apps/user/lib/l10n/app_fr.arb`:

```json
"locationPermissionRationale": "Amansi utilise votre position pour vous trouver plus vite.",
"tryAgainAction": "Réessayer",
"openSettingsAction": "Ouvrir les paramètres",
"gpsDisabledMessage": "Le GPS est désactivé.",
"locationUnavailableMessage": "Position indisponible.",
"searchAddressHint": "Rechercher une adresse"
```

`apps/user/lib/l10n/app_en.arb`:

```json
"locationPermissionRationale": "Amansi uses your location to find you faster.",
"tryAgainAction": "Try again",
"openSettingsAction": "Open settings",
"gpsDisabledMessage": "GPS is turned off.",
"locationUnavailableMessage": "Location unavailable.",
"searchAddressHint": "Search for an address"
```

- [ ] **Step 4: Implement `AddressMapPicker`**

```dart
// apps/user/lib/features/addresses/presentation/widgets/address_map_picker.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/location_service.dart';
import '../../data/place_autocomplete_service.dart';

class PickedLocation {
  const PickedLocation({
    required this.latitude,
    required this.longitude,
    this.street,
    this.neighborhood,
    this.city,
  });

  final double latitude;
  final double longitude;
  final String? street;
  final String? neighborhood;
  final String? city;
}

class AddressMapPicker extends StatefulWidget {
  const AddressMapPicker({
    super.key,
    required this.initial,
    required this.onPicked,
    this.locationService,
    this.placeService,
    this.mapBuilder,
  });

  final LatLng initial;
  final ValueChanged<PickedLocation> onPicked;
  final LocationService? locationService;
  final PlaceAutocompleteService? placeService;
  final Widget Function(LatLng center, ValueChanged<LatLng> onPinMoved)? mapBuilder;

  @override
  State<AddressMapPicker> createState() => _AddressMapPickerState();
}

class _AddressMapPickerState extends State<AddressMapPicker> {
  late LatLng _center = widget.initial;
  LocationPermissionStatus _permission = LocationPermissionStatus.notRequested;
  bool _serviceEnabled = true;
  bool _resolvingGps = false;
  bool _locationUnavailable = false;
  List<PlacePrediction> _predictions = const [];
  Timer? _debounce;
  final _searchController = TextEditingController();

  LocationService get _locationService => widget.locationService ?? GeolocatorLocationService();
  PlaceAutocompleteService get _placeService => widget.placeService!;

  @override
  void initState() {
    super.initState();
    _refreshLocationState();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshLocationState() async {
    final enabled = await _locationService.isLocationServiceEnabled();
    final permission = await _locationService.checkPermission();
    if (!mounted) return;
    setState(() {
      _serviceEnabled = enabled;
      _permission = permission;
    });
    if (enabled && permission == LocationPermissionStatus.granted) {
      await _useCurrentPosition();
    }
  }

  Future<void> _useCurrentPosition() async {
    setState(() {
      _resolvingGps = true;
      _locationUnavailable = false;
    });
    try {
      final position = await _locationService.currentPosition();
      if (!mounted) return;
      setState(() {
        _center = position;
        _resolvingGps = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _resolvingGps = false;
        _locationUnavailable = true;
      });
    }
  }

  Future<void> _requestPermission() async {
    final status = await _locationService.requestPermission();
    if (!mounted) return;
    setState(() => _permission = status);
    if (status == LocationPermissionStatus.granted) {
      await _useCurrentPosition();
    }
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final results = await _placeService.suggest(
        query,
        biasLatitude: _center.latitude,
        biasLongitude: _center.longitude,
      );
      if (!mounted) return;
      setState(() => _predictions = results);
    });
  }

  Future<void> _selectPrediction(PlacePrediction prediction) async {
    final resolved = await _placeService.details(prediction.placeId);
    if (!mounted) return;
    setState(() {
      _center = LatLng(latitude: resolved.latitude, longitude: resolved.longitude);
      _predictions = const [];
      _searchController.clear();
    });
    widget.onPicked(PickedLocation(
      latitude: resolved.latitude,
      longitude: resolved.longitude,
      street: resolved.street,
      neighborhood: resolved.neighborhood,
      city: resolved.city,
    ));
  }

  void _onPinMoved(LatLng point) {
    setState(() => _center = point);
    widget.onPicked(PickedLocation(latitude: point.latitude, longitude: point.longitude));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(hintText: l10n.searchAddressHint, prefixIcon: const Icon(Icons.search)),
          onChanged: _onQueryChanged,
        ),
        if (_predictions.isNotEmpty)
          Column(
            children: _predictions
                .map((prediction) => ListTile(
                      title: Text(prediction.description),
                      onTap: () => _selectPrediction(prediction),
                    ))
                .toList(),
          )
        else
          SizedBox(height: 260, child: _buildMapArea(context, l10n)),
      ],
    );
  }

  Widget _buildMapArea(BuildContext context, AppLocalizations l10n) {
    if (!_serviceEnabled) {
      return Center(child: Text(l10n.gpsDisabledMessage));
    }
    switch (_permission) {
      case LocationPermissionStatus.notRequested:
      case LocationPermissionStatus.denied:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.locationPermissionRationale, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _requestPermission, child: Text(l10n.tryAgainAction)),
            ],
          ),
        );
      case LocationPermissionStatus.deniedForever:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.locationPermissionRationale, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _locationService.openAppSettings,
                child: Text(l10n.openSettingsAction),
              ),
            ],
          ),
        );
      case LocationPermissionStatus.granted:
        if (_resolvingGps) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        if (_locationUnavailable) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.locationUnavailableMessage),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _useCurrentPosition, child: Text(l10n.tryAgainAction)),
              ],
            ),
          );
        }
        return (widget.mapBuilder ?? _defaultMapBuilder)(_center, _onPinMoved);
    }
  }

  Widget _defaultMapBuilder(LatLng center, ValueChanged<LatLng> onPinMoved) {
    return maps.GoogleMap(
      initialCameraPosition: maps.CameraPosition(
        target: maps.LatLng(center.latitude, center.longitude),
        zoom: 16,
      ),
      markers: {
        maps.Marker(
          markerId: const maps.MarkerId('picked'),
          position: maps.LatLng(center.latitude, center.longitude),
          draggable: true,
          onDragEnd: (position) => onPinMoved(LatLng(latitude: position.latitude, longitude: position.longitude)),
        ),
      },
      onTap: (position) => onPinMoved(LatLng(latitude: position.latitude, longitude: position.longitude)),
    );
  }
}
```

Because `LatLng` (Task 6) and `google_maps_flutter`'s own `LatLng` share a name, the map package is
imported with the `maps.` prefix throughout this file — every other file in this feature uses the
unqualified `LatLng` from `location_service.dart`.

- [ ] **Step 5: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/features/addresses/address_map_picker_test.dart`
Expected: PASS (6 tests)

- [ ] **Step 6: Commit**

```bash
cd apps/user
git add lib/features/addresses/presentation/widgets/address_map_picker.dart \
  lib/l10n/app_fr.arb lib/l10n/app_en.arb \
  test/features/addresses/address_map_picker_test.dart
git commit -m "feat: add AddressMapPicker with search, pin-drag, and permission states"
```

---

### Task 11: The real `AddressFormScreen`

**Files:**
- Modify: `apps/user/lib/features/addresses/presentation/screens/address_form_screen.dart`
  (replaces Task 9's placeholder)
- Modify: `apps/user/lib/l10n/app_fr.arb`, `apps/user/lib/l10n/app_en.arb`
- Test: `apps/user/test/features/addresses/address_form_screen_test.dart`

**Interfaces:**
- Consumes: `AddressMapPicker`, `PickedLocation` (Task 10); `AddressRepository` (Task 4);
  `addressListProvider`, `selectedAddressProvider` (Task 5); `PhoneNumberField`,
  `isValidLocalPhoneDigits`, `toE164`, `AmansiTextField`, `AmansiButton`
  (`amansi_design_system`, already exist); `addressLabelOf`, `AddressLabel`
  (Task 8, reused to pre-select the segmented control when editing).
- Produces: `AddressFormScreen({AddressDto? existing})` — `existing == null` is create mode,
  otherwise edit mode. Task 9's `AddressListScreen` already pushes this with `existing:` set for
  edit and unset for create.

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/features/addresses/address_form_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/screens/address_form_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';

Widget _wrap(FakeAddressRepository repository, {FakeSelectedAddressStore? store, AddressFormScreen? screen}) {
  return ProviderScope(
    overrides: [
      addressRepositoryProvider.overrideWithValue(repository),
      selectedAddressStoreProvider.overrideWithValue(store ?? FakeSelectedAddressStore()),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen ?? const AddressFormScreen(),
    ),
  );
}

void main() {
  testWidgets('the save button is disabled until required fields are valid', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    final saveButton = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save'));
    expect(saveButton.onPressed, isNull);

    await tester.enterText(find.widgetWithText(TextField, 'Recipient name'), 'Awa Traore');
    await tester.enterText(find.byType(TextField).at(1), '70000000');
    await tester.pump();

    final enabledButton = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save'));
    expect(enabledButton.onPressed, isNotNull);
  });

  testWidgets('submitting a valid new address calls create and pops', (tester) async {
    final repository = FakeAddressRepository();
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Recipient name'), 'Awa Traore');
    await tester.enterText(find.byType(TextField).at(1), '70000000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.addresses, hasLength(1));
    expect(repository.addresses.first.recipientPhone, '+22370000000');
  });

  testWidgets('a 409 conflict shows the address-limit message', (tester) async {
    final repository = FakeAddressRepository()
      ..createError = const ApiException(kind: ApiErrorKind.domainRuleViolated, detail: 'CONFLICT');
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Recipient name'), 'Awa Traore');
    await tester.enterText(find.byType(TextField).at(1), '70000000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('10 saved addresses'), findsOneWidget);
  });

  testWidgets('editing a saved address prefills its fields', (tester) async {
    final existing = buildAddress(recipientName: 'Bakary Coulibaly', recipientPhone: '+22371111111');
    await tester.pumpWidget(_wrap(FakeAddressRepository(), screen: AddressFormScreen(existing: existing)));
    await tester.pumpAndSettle();

    expect(find.text('Bakary Coulibaly'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/features/addresses/address_form_screen_test.dart`
Expected: FAIL — the placeholder screen from Task 9 has none of these fields yet.

- [ ] **Step 3: Add the remaining l10n strings**

`apps/user/lib/l10n/app_fr.arb`:

```json
"newAddressTitle": "Nouvelle adresse",
"editAddressTitle": "Modifier l'adresse",
"recipientNameHint": "Nom du destinataire",
"recipientPhoneHint": "Téléphone du destinataire",
"landmarkHint": "Point de repère",
"streetHint": "Rue",
"neighborhoodHint": "Quartier",
"cityHint": "Ville",
"buildingDetailsHint": "Bâtiment, étage, porte",
"deliveryNoteHint": "Instructions de livraison",
"customLabelHint": "Nom de l'adresse",
"saveAction": "Enregistrer",
"addressLimitReached": "Vous avez atteint la limite de 10 adresses enregistrées. Supprimez-en une pour en ajouter une nouvelle."
```

`apps/user/lib/l10n/app_en.arb`:

```json
"newAddressTitle": "New address",
"editAddressTitle": "Edit address",
"recipientNameHint": "Recipient name",
"recipientPhoneHint": "Recipient phone",
"landmarkHint": "Landmark",
"streetHint": "Street",
"neighborhoodHint": "Neighborhood",
"cityHint": "City",
"buildingDetailsHint": "Building, floor, door",
"deliveryNoteHint": "Delivery instructions",
"customLabelHint": "Address name",
"saveAction": "Save",
"addressLimitReached": "You've reached the 10 saved addresses limit. Delete one to add another."
```

- [ ] **Step 4: Implement the real `AddressFormScreen`**

```dart
// apps/user/lib/features/addresses/presentation/screens/address_form_screen.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/address_dto.dart';
import '../../data/location_service.dart';
import '../providers/address_list_provider.dart';
import '../providers/selected_address_provider.dart';
import '../widgets/address_label_badge.dart';
import '../widgets/address_map_picker.dart';

class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key, this.existing});

  final AddressDto? existing;

  bool get isEditing => existing != null;

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  late double _latitude = widget.existing?.latitude ?? 12.6392;
  late double _longitude = widget.existing?.longitude ?? -8.0029;
  late final _recipientNameController = TextEditingController(text: widget.existing?.recipientName ?? '');
  late final _recipientPhoneController = TextEditingController(
    text: widget.existing != null ? widget.existing!.recipientPhone.replaceFirst(maliCountryCode, '') : '',
  );
  late final _landmarkController = TextEditingController(text: widget.existing?.landmark ?? '');
  late final _customLabelController = TextEditingController(
    text: widget.existing != null && _initialLabelKind == AddressLabel.custom ? widget.existing!.label : '',
  );
  late final _streetController = TextEditingController(text: widget.existing?.street ?? '');
  late final _neighborhoodController = TextEditingController(text: widget.existing?.neighborhood ?? '');
  late final _cityController = TextEditingController(text: widget.existing?.city ?? '');
  late final _buildingDetailsController = TextEditingController(text: widget.existing?.buildingDetails ?? '');
  late final _deliveryNoteController = TextEditingController(text: widget.existing?.deliveryNote ?? '');
  late AddressLabel _labelKind = _initialLabelKind;
  bool _saving = false;
  String? _errorText;

  AddressLabel get _initialLabelKind {
    final label = widget.existing?.label;
    if (label == null) return AddressLabel.home;
    if (label == 'Home') return AddressLabel.home;
    if (label == 'Office') return AddressLabel.office;
    return AddressLabel.custom;
  }

  @override
  void dispose() {
    _recipientNameController.dispose();
    _recipientPhoneController.dispose();
    _landmarkController.dispose();
    _customLabelController.dispose();
    _streetController.dispose();
    _neighborhoodController.dispose();
    _cityController.dispose();
    _buildingDetailsController.dispose();
    _deliveryNoteController.dispose();
    super.dispose();
  }

  bool get _isValid {
    final landmark = _landmarkController.text.trim();
    final recipientName = _recipientNameController.text.trim();
    return recipientName.isNotEmpty &&
        recipientName.length <= 100 &&
        isValidLocalPhoneDigits(_recipientPhoneController.text.trim()) &&
        landmark.length >= 3 &&
        landmark.length <= 200 &&
        (_labelKind != AddressLabel.custom || _customLabelController.text.trim().isNotEmpty);
  }

  String _resolvedLabel(AppLocalizations l10n) {
    switch (_labelKind) {
      case AddressLabel.home:
        return 'Home';
      case AddressLabel.office:
        return 'Office';
      case AddressLabel.custom:
        return _customLabelController.text.trim();
    }
  }

  String? _orNull(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  void _onPicked(PickedLocation picked) {
    setState(() {
      _latitude = picked.latitude;
      _longitude = picked.longitude;
      if (picked.street != null) _streetController.text = picked.street!;
      if (picked.neighborhood != null) _neighborhoodController.text = picked.neighborhood!;
      if (picked.city != null) _cityController.text = picked.city!;
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _errorText = null;
    });

    final repository = ref.read(addressRepositoryProvider);
    try {
      final AddressDto saved;
      if (widget.isEditing) {
        saved = await repository.update(
          addressId: widget.existing!.id,
          label: _resolvedLabel(l10n),
          latitude: _latitude,
          longitude: _longitude,
          landmark: _landmarkController.text.trim(),
          deliveryNote: _orNull(_deliveryNoteController),
          recipientName: _recipientNameController.text.trim(),
          recipientPhone: toE164(_recipientPhoneController.text.trim()),
          street: _orNull(_streetController),
          neighborhood: _orNull(_neighborhoodController),
          city: _orNull(_cityController),
          buildingDetails: _orNull(_buildingDetailsController),
        );
      } else {
        saved = await repository.create(
          label: _resolvedLabel(l10n),
          latitude: _latitude,
          longitude: _longitude,
          landmark: _landmarkController.text.trim(),
          deliveryNote: _orNull(_deliveryNoteController),
          recipientName: _recipientNameController.text.trim(),
          recipientPhone: toE164(_recipientPhoneController.text.trim()),
          street: _orNull(_streetController),
          neighborhood: _orNull(_neighborhoodController),
          city: _orNull(_cityController),
          buildingDetails: _orNull(_buildingDetailsController),
        );
      }
      ref.invalidate(addressListProvider);
      if (!widget.isEditing) {
        await ref.read(selectedAddressProvider.notifier).select(saved);
      }
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      setState(() {
        _saving = false;
        _errorText = error.detail == 'CONFLICT' ? l10n.addressLimitReached : localizeApiError(context, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? l10n.editAddressTitle : l10n.newAddressTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          AddressMapPicker(
            initial: LatLng(latitude: _latitude, longitude: _longitude),
            onPicked: _onPicked,
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiTextField(
            label: l10n.recipientNameHint,
            hintText: l10n.recipientNameHint,
            controller: _recipientNameController,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AmansiSpacing.m),
          PhoneNumberField(
            controller: _recipientPhoneController,
            placeholder: l10n.recipientPhoneHint,
          ),
          const SizedBox(height: AmansiSpacing.m),
          SegmentedButton<AddressLabel>(
            segments: [
              ButtonSegment(value: AddressLabel.home, label: Text(l10n.labelHome)),
              ButtonSegment(value: AddressLabel.office, label: Text(l10n.labelOffice)),
              ButtonSegment(value: AddressLabel.custom, label: Text(l10n.labelCustom)),
            ],
            selected: {_labelKind},
            onSelectionChanged: (selection) => setState(() => _labelKind = selection.first),
          ),
          if (_labelKind == AddressLabel.custom) ...[
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextField(
              hintText: l10n.customLabelHint,
              controller: _customLabelController,
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: AmansiSpacing.m),
          AmansiTextField(
            label: l10n.landmarkHint,
            hintText: l10n.landmarkHint,
            controller: _landmarkController,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiTextField(hintText: l10n.streetHint, controller: _streetController),
          const SizedBox(height: AmansiSpacing.m),
          AmansiTextField(hintText: l10n.neighborhoodHint, controller: _neighborhoodController),
          const SizedBox(height: AmansiSpacing.m),
          AmansiTextField(hintText: l10n.cityHint, controller: _cityController),
          const SizedBox(height: AmansiSpacing.m),
          AmansiTextField(hintText: l10n.buildingDetailsHint, controller: _buildingDetailsController),
          const SizedBox(height: AmansiSpacing.m),
          AmansiTextField(hintText: l10n.deliveryNoteHint, controller: _deliveryNoteController),
          if (_errorText != null) ...[
            const SizedBox(height: AmansiSpacing.m),
            Text(_errorText!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: AmansiSpacing.l),
          AmansiButton(
            label: l10n.saveAction,
            loading: _saving,
            onPressed: _isValid ? _save : null,
          ),
        ],
      ),
    );
  }
}
```

`_recipientPhoneController`'s initial text strips the stored `+223` prefix (via
`replaceFirst(maliCountryCode, '')`) since `PhoneNumberField` displays only the local digits, the
same way the auth screens already do; `toE164` re-adds it on save.

- [ ] **Step 5: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/features/addresses/address_form_screen_test.dart`
Expected: PASS (4 tests)

- [ ] **Step 6: Run the full test suite**

Run: `cd apps/user && flutter test`
Expected: PASS — every test file from every earlier task, plus this one, green together.

- [ ] **Step 7: Commit**

```bash
cd apps/user
git add lib/features/addresses/presentation/screens/address_form_screen.dart \
  lib/l10n/app_fr.arb lib/l10n/app_en.arb \
  test/features/addresses/address_form_screen_test.dart
git commit -m "feat: implement AddressFormScreen for create and edit"
```

---

### Task 12: Reach the feature from Home, final verification, and doc update

**Files:**
- Modify: `apps/user/lib/features/home/presentation/screens/home_screen.dart`
- Modify: `docs/USER.md`
- Test: `apps/user/test/features/home/home_screen_test.dart` (read first; extend, don't replace)

**Interfaces:**
- Consumes: `AddressListScreen` (Task 9).
- Produces: a reachable entry point — no new public interface for later sub-projects beyond what
  Tasks 1–11 already produced (`selectedAddressProvider` and `addressRepositoryProvider` remain
  the two this sub-project promised).

- [ ] **Step 1: Read the existing `home_screen_test.dart` and add a failing test for the new entry point**

Read `apps/user/test/features/home/home_screen_test.dart` first to match its existing `_wrap`
helper exactly, then add:

```dart
testWidgets('the addresses icon navigates to AddressListScreen', (tester) async {
  await tester.pumpWidget(_wrap(const HomeScreen()));

  await tester.tap(find.byIcon(Icons.location_on_outlined));
  await tester.pumpAndSettle();

  expect(find.byType(AddressListScreen), findsOneWidget);
});
```

Add the matching import at the top of the test file:

```dart
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd apps/user && flutter test test/features/home/home_screen_test.dart`
Expected: FAIL — no such icon exists on `HomeScreen` yet.

- [ ] **Step 3: Add the temporary entry point to `HomeScreen`**

In `apps/user/lib/features/home/presentation/screens/home_screen.dart`, add the import:

```dart
import '../../../addresses/presentation/screens/address_list_screen.dart';
```

Add a new `IconButton` to the `AppBar.actions` list, before the existing lock icon:

```dart
          IconButton(
            icon: const Icon(Icons.location_on_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (context) => const AddressListScreen()),
            ),
          ),
```

- [ ] **Step 4: Run the test to verify it passes**

Run: `cd apps/user && flutter test test/features/home/home_screen_test.dart`
Expected: PASS

- [ ] **Step 5: Run static analysis**

Run: `cd apps/user && flutter analyze`
Expected: no issues.

- [ ] **Step 6: Run the full test suite one final time**

Run: `cd apps/user && flutter test`
Expected: PASS — every test across all 12 tasks.

- [ ] **Step 7: Flip `docs/USER.md`'s §5 status row to Implemented**

In `docs/USER.md`, in the Implementation Status table, change the row for `5 | Location and
Address Management` from:

```
| 5 | Location and Address Management | ⏳ Not started | **In brainstorming now** — first sub-project after auth |
```

to:

```
| 5 | Location and Address Management | ✅ Implemented | List/create/edit/delete/default and the selected-address provider ship in `apps/user`; the Home banner UI itself is sub-project 2's job (§7) |
```

- [ ] **Step 8: Commit**

```bash
cd apps/user
git add lib/features/home/presentation/screens/home_screen.dart test/features/home/home_screen_test.dart
git commit -m "feat: reach the addresses list from a temporary Home entry point"
cd ..
git add docs/USER.md
git commit -m "docs: mark the customer app's saved addresses section as implemented"
```
