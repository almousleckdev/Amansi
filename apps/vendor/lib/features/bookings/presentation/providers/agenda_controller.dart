import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';
import '../../../restaurant/presentation/providers/current_location_provider.dart';
import '../../data/booking_agenda.dart';
import 'agenda_day_provider.dart';

class AgendaController extends RefreshableController<BookingAgenda?> {
  @override
  Future<BookingAgenda?> build() {
    ref
      ..watch(currentLocationProvider.select((location) => location?.id))
      ..watch(agendaDayProvider);
    return super.build();
  }

  @override
  Future<BookingAgenda?> load() async {
    final location = ref.read(currentLocationProvider);
    if (location == null) return null;
    return ref.read(bookingRepositoryProvider).agenda(location.id, ref.read(agendaDayProvider));
  }
}
