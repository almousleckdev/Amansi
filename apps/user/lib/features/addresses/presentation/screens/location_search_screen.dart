import 'dart:async';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/location_permission_status.dart';
import '../../data/lat_lng.dart';
import '../../data/location_service.dart';
import '../../data/geolocator_location_service.dart';
import '../../data/place_prediction.dart';
import '../../data/place_lookup_exception.dart';
import '../../data/place_autocomplete_service.dart';
import 'picked_location.dart';

class LocationSearchScreen extends StatefulWidget {
  const LocationSearchScreen({
    super.key,
    required this.title,
    required this.initial,
    this.autoLocate = true,
    this.locationService,
    required this.placeService,
    this.mapBuilder,
  });

  final String title;
  final LatLng initial;
  final bool autoLocate;
  final LocationService? locationService;
  final PlaceAutocompleteService placeService;
  final Widget Function(LatLng center, ValueChanged<LatLng> onPinMoved)?
  mapBuilder;

  @override
  State<LocationSearchScreen> createState() => _LocationSearchScreenState();
}

class _LocationSearchScreenState extends State<LocationSearchScreen> {
  late LatLng _center = widget.initial;
  LocationPermissionStatus _permission = LocationPermissionStatus.notRequested;
  bool _serviceEnabled = true;
  bool _resolvingGps = false;
  bool _locationUnavailable = false;
  bool _askedForPermissionOnOpen = false;
  String? _searchError;
  List<PlacePrediction> _predictions = const [];
  Timer? _debounce;
  final _searchController = TextEditingController();

  LocationService get _locationService =>
      widget.locationService ?? GeolocatorLocationService();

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
    if (!widget.autoLocate || !enabled) return;
    if (permission == LocationPermissionStatus.granted) {
      await _useCurrentPosition();
    } else if (_canAskForPermission(permission) && !_askedForPermissionOnOpen) {
      _askedForPermissionOnOpen = true;
      await _requestPermission();
    }
  }

  bool _canAskForPermission(LocationPermissionStatus permission) =>
      permission == LocationPermissionStatus.notRequested || permission == LocationPermissionStatus.denied;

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
      try {
        final results = await widget.placeService.suggest(
          query,
          biasLatitude: _center.latitude,
          biasLongitude: _center.longitude,
        );
        if (!mounted) return;
        setState(() {
          _predictions = results;
          _searchError = null;
        });
      } on PlaceLookupException {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        setState(() {
          _predictions = const [];
          _searchError = l10n.searchUnavailableMessage;
        });
      }
    });
  }

  Future<void> _selectPrediction(PlacePrediction prediction) async {
    try {
      final resolved = await widget.placeService.details(prediction.placeId);
      if (!mounted) return;
      Navigator.of(context).pop(
        PickedLocation(
          latitude: resolved.latitude,
          longitude: resolved.longitude,
          street: resolved.street,
          neighborhood: resolved.neighborhood,
          city: resolved.city,
        ),
      );
    } on PlaceLookupException {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _predictions = const [];
        _searchError = l10n.searchUnavailableMessage;
      });
    }
  }

  void _onPinMoved(LatLng point) {
    setState(() => _center = point);
  }

  void _confirmPinnedLocation() {
    Navigator.of(context).pop(
      PickedLocation(latitude: _center.latitude, longitude: _center.longitude),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AmansiAppBar(title: widget.title),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AmansiSpacing.m,
              AmansiSpacing.s,
              AmansiSpacing.m,
              AmansiSpacing.s,
            ),
            child: AmansiSearchBar(
              hintText: l10n.searchAddressHint,
              controller: _searchController,
              onChanged: _onQueryChanged,
              autofocus: true,
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: _buildMapArea(context, l10n)),
                Positioned(
                  right: AmansiSpacing.m,
                  bottom: AmansiSpacing.m,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AmansiColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: AmansiTappable(
                      onTap: _useCurrentPosition,
                      child: const Padding(
                        padding: EdgeInsets.all(AmansiSpacing.s),
                        child: AmansiIcon(
                          AmansiIcons.myLocation,
                          color: AmansiColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildBottomPanel(l10n),
        ],
      ),
    );
  }

  Widget _buildBottomPanel(AppLocalizations l10n) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 280),
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: ColoredBox(
          color: AmansiColors.surface,
          child: SafeArea(
            top: false,
            child: _searchError != null
                ? Padding(
                    padding: const EdgeInsets.all(AmansiSpacing.m),
                    child: Text(
                      _searchError!,
                      style: const TextStyle(color: AmansiColors.danger),
                    ),
                  )
                : _predictions.isNotEmpty
                ? ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                      vertical: AmansiSpacing.s,
                    ),
                    itemCount: _predictions.length,
                    separatorBuilder: (context, index) => const AmansiDivider(),
                    itemBuilder: (context, index) {
                      final prediction = _predictions[index];
                      return AmansiListTile(
                        leading: const AmansiIcon(
                          AmansiIcons.place,
                          color: AmansiColors.primary,
                        ),
                        title: Text(prediction.description),
                        onTap: () => _selectPrediction(prediction),
                      );
                    },
                  )
                : Padding(
                    padding: const EdgeInsets.all(AmansiSpacing.m),
                    child: SizedBox(
                      width: double.infinity,
                      child: AmansiButton(
                        label: l10n.useThisLocationAction,
                        onPressed: _confirmPinnedLocation,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget? _statusBanner(AppLocalizations l10n) {
    if (!widget.autoLocate) return null;
    if (!_serviceEnabled) {
      return _StatusBannerContent(
        icon: AmansiIcons.locationOff,
        message: l10n.gpsDisabledMessage,
      );
    }
    switch (_permission) {
      case LocationPermissionStatus.notRequested:
      case LocationPermissionStatus.denied:
        return _StatusBannerContent(
          icon: AmansiIcons.locationOn,
          message: l10n.locationPermissionRationale,
          actionLabel: l10n.tryAgainAction,
          onAction: _requestPermission,
        );
      case LocationPermissionStatus.deniedForever:
        return _StatusBannerContent(
          icon: AmansiIcons.locationOff,
          message: l10n.locationPermissionRationale,
          actionLabel: l10n.openSettingsAction,
          onAction: _locationService.openAppSettings,
        );
      case LocationPermissionStatus.granted:
        if (_resolvingGps) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        if (_locationUnavailable) {
          return _StatusBannerContent(
            icon: AmansiIcons.error,
            message: l10n.locationUnavailableMessage,
            actionLabel: l10n.tryAgainAction,
            onAction: _useCurrentPosition,
          );
        }
        return null;
    }
  }

  Widget _buildMapArea(BuildContext context, AppLocalizations l10n) {
    final map = (widget.mapBuilder ?? _defaultMapBuilder)(_center, _onPinMoved);
    final banner = _statusBanner(l10n);
    if (banner == null) {
      return map;
    }
    return Stack(
      children: [
        Positioned.fill(child: map),
        Positioned(
          left: AmansiSpacing.m,
          right: AmansiSpacing.m,
          top: AmansiSpacing.m,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AmansiColors.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(AmansiSpacing.l),
              child: banner,
            ),
          ),
        ),
      ],
    );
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
          onDragEnd: (position) => onPinMoved(
            LatLng(latitude: position.latitude, longitude: position.longitude),
          ),
        ),
      },
      onTap: (position) => onPinMoved(
        LatLng(latitude: position.latitude, longitude: position.longitude),
      ),
    );
  }
}

class _StatusBannerContent extends StatelessWidget {
  const _StatusBannerContent({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final AmansiIconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AmansiIcon(icon, color: AmansiColors.primary, size: 32),
        const SizedBox(height: AmansiSpacing.s),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AmansiColors.textPrimary),
        ),
        if (actionLabel != null) ...[
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(label: actionLabel!, onPressed: onAction),
          ),
        ],
      ],
    );
  }
}
