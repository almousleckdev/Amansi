import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/pricing_rules_dto.dart';

final pricingRulesProvider = FutureProvider<PricingRulesDto>((ref) => ref.watch(pricingRepositoryProvider).rules());
