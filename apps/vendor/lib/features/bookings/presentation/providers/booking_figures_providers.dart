import '../../../../core/providers/network_providers.dart';
import '../../../money/presentation/providers/period_providers.dart';

final bookingFiguresProviders = periodProviders((ref, period) => ref.read(bookingRepositoryProvider).figures(period));
