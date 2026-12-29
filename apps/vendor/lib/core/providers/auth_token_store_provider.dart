import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authTokenStoreProvider = Provider<AuthTokenStore>((ref) => AuthTokenStore(actor: ApiActor.vendor));
