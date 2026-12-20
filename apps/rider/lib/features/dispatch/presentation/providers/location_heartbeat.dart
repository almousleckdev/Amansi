import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/geo_position.dart';
import '../../../../core/location/latest_fix_sender.dart';
import '../../../../core/location/location_fix_filter.dart';
import '../../../../core/location/location_permission_status.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/app_resume_provider.dart';
import '../../../../core/providers/location_service_provider.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/time/clock_provider.dart';
import '../../data/driver_availability.dart';
import 'background_tracking_notice_provider.dart';
import 'dispatch_timing.dart';
import 'location_problem.dart';
import 'location_problem_provider.dart';
import 'presence_controller.dart';

class LocationHeartbeat extends AutoDisposeNotifier<void> {
  Timer? _timer;
  Timer? _streamRestart;
  StreamSubscription<GeoPosition>? _movements;
  StreamSubscription<void>? _resumes;
  LatestFixSender? _sender;
  GeoPosition? _latest;
  DriverAvailability? _scheduledFor;
  DateTime? _lastAcceptedAt;

  @override
  void build() {
    ref.onDispose(_dispose);
    _resumes = ref.read(appResumeProvider).listen((_) => _onResume());
    ref.listen(presenceProvider, (_, next) => _schedule(next.valueOrNull?.availability), fireImmediately: true);
  }

  void _schedule(DriverAvailability? availability) {
    if (availability == _scheduledFor) return;
    _stop();
    _scheduledFor = availability;
    if (availability == null || !availability.isOnline) return;
    _sender = LatestFixSender(send: _upload, shouldRetry: _isTransient, onRejected: _onRejected);
    final onDelivery = availability == DriverAvailability.onDelivery;
    _timer = Timer.periodic(
      onDelivery ? DispatchTiming.deliveryHeartbeat : DispatchTiming.idleHeartbeat,
      (_) => unawaited(_beat()),
    );
    if (onDelivery) _startStream();
    unawaited(_beat());
  }

  Future<void> _beat() async {
    final scheduledFor = _scheduledFor;
    final latest = _latest;
    final fresh =
        latest != null && ref.read(clockProvider)().difference(latest.recordedAt) <= DispatchTiming.freshStreamFix;
    if (scheduledFor == DriverAvailability.onDelivery && fresh) {
      _accept(latest);
      return;
    }
    await _sampleCurrentPosition(scheduledFor);
  }

  Future<void> _sampleCurrentPosition(DriverAvailability? scheduledFor) async {
    try {
      if (!await _hasLocationAccess()) {
        if (_scheduledFor == scheduledFor) await ref.read(presenceProvider.notifier).goOffline();
        return;
      }
      final fix = await ref.read(locationServiceProvider).currentPosition();
      if (_scheduledFor == scheduledFor) _accept(fix);
    } on Object {
      return;
    }
  }

  void _accept(GeoPosition fix) {
    final now = ref.read(clockProvider)();
    final lastAcceptedAt = _lastAcceptedAt;
    final relaxed = lastAcceptedAt == null || now.difference(lastAcceptedAt) > DispatchTiming.relaxedFilterAfter;
    if (!LocationFixFilter.accepts(fix, relaxed: relaxed)) return;
    _lastAcceptedAt = now;
    _sender?.submit(fix);
  }

  void _startStream() {
    _movements?.cancel();
    _streamRestart?.cancel();
    try {
      _movements = ref
          .read(locationServiceProvider)
          .positionStream(backgroundNotice: ref.read(backgroundTrackingNoticeProvider))
          .listen(
            (fix) => _latest = fix,
            onError: (Object _) => _scheduleStreamRestart(),
            onDone: _scheduleStreamRestart,
          );
    } on Object {
      _scheduleStreamRestart();
    }
  }

  void _scheduleStreamRestart() {
    if (_scheduledFor != DriverAvailability.onDelivery) return;
    _streamRestart?.cancel();
    _streamRestart = Timer(DispatchTiming.streamRestartDelay, _startStream);
  }

  void _onResume() {
    if (_scheduledFor != DriverAvailability.onDelivery) return;
    _startStream();
    unawaited(_beat());
  }

  Future<bool> _hasLocationAccess() async {
    final location = ref.read(locationServiceProvider);
    var permission = await location.checkPermission();
    if (permission != LocationPermissionStatus.granted) permission = await location.requestPermission();
    return permission == LocationPermissionStatus.granted;
  }

  Future<void> _upload(GeoPosition fix) async {
    await ref.read(dispatchRepositoryProvider).reportLocation(fix);
    ref.read(locationProblemProvider.notifier).state = null;
  }

  bool _isTransient(Object error) =>
      error is ApiException && (error.kind == ApiErrorKind.network || error.kind == ApiErrorKind.unknown);

  void _onRejected(Object error) {
    if (error is! ApiException) return;
    if (error.kind == ApiErrorKind.conflict) {
      unawaited(ref.read(presenceProvider.notifier).refresh());
    } else if (error.kind == ApiErrorKind.domainRuleViolated) {
      ref.read(locationProblemProvider.notifier).state = LocationProblem.fromCode(error.code);
    }
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _streamRestart?.cancel();
    _streamRestart = null;
    _movements?.cancel();
    _movements = null;
    _sender?.dispose();
    _sender = null;
    _latest = null;
    _lastAcceptedAt = null;
    _scheduledFor = null;
  }

  void _dispose() {
    _resumes?.cancel();
    _resumes = null;
    _stop();
  }
}

final locationHeartbeatProvider = NotifierProvider.autoDispose<LocationHeartbeat, void>(LocationHeartbeat.new);
