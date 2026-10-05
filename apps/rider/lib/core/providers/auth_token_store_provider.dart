import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/auth_token_store.dart';

final authTokenStoreProvider = Provider<AuthTokenStore>((ref) => AuthTokenStore());
