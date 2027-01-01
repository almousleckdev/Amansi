import 'package:amansi_external_links/amansi_external_links.dart';
import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;

import 'geolocator_location_service.dart';
import 'lat_lng.dart';
import 'location_banner.dart';
import 'location_service.dart';
import 'picked_location.dart';
import 'place_autocomplete_service.dart';
import 'place_lookup_exception.dart';
import 'place_prediction.dart';
import 'strings/location_picker_strings.dart';

class LocationSearchScreen extends StatefulWidget {
  const LocationSearchScreen({
    super.key,
    required this.title,
    required this.initial,
    this.autoLocate = true,
    this.locationService,
    this.placeService,
    this.mapBuilder,
  });

  final String title;
  final LatLng initial;
  final bool autoLocate;
  final LocationService? locationService;
  final PlaceAutocompleteService? placeService;
  final Widget Function(LatLng center, ValueChanged<LatLng> onPinMoved)? mapBuilder;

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
  maps.GoogleMapController? _mapController;

  LocationService get _locationService => widget.locationService ?? GeolocatorLocationService();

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
      _moveCameraTo(position);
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

  void _onQueryChanged(PlaceAutocompleteService places, String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final results = await places.suggest(query, biasLatitude: _center.latitude, biasLongitude: _center.longitude);
        if (!mounted) return;
        setState(() {
          _predictions = results;
          _searchError = null;
        });
      } on PlaceLookupException {
        if (!mounted) return;
        final strings = LocationPickerStrings.of(context);
        setState(() {
          _predictions = const [];
          _searchError = strings.searchUnavailable;
        });
      }
    });
  }

  Future<void> _selectPrediction(PlaceAutocompleteService places, PlacePrediction prediction) async {
    try {
      final resolved = await places.details(prediction.placeId);
      if (!mounted) return;
      Navigator.of(context).pop(
        PickedLocation(
          latitude: resolved.latitude,
          longitude: resolved.longitude,
          street: resolved.street,
          neighborhood: resolved.neighborhood,
          city: resolved.city,
          region: resolved.region,
        ),
      );
    } on PlaceLookupException {
      if (!mounted) return;
      final strings = LocationPickerStrings.of(context);
      setState(() {
        _predictions = const [];
        _searchError = strings.searchUnavailable;
      });
    }
  }

  void _onPinMoved(LatLng point) {
    setState(() => _center = point);
  }

  void _moveCameraTo(LatLng target) {
    _mapController?.animateCamera(maps.CameraUpdate.newLatLng(maps.LatLng(target.latitude, target.longitude)));
  }

  Future<void> _confirmPinnedLocation() async {
    final pinned = _center;
    final places = widget.placeService;
    if (places == null) {
      Navigator.of(context).pop(PickedLocation(latitude: pinned.latitude, longitude: pinned.longitude));
      return;
    }
    try {
      final resolved = await places.reverseGeocode(pinned.latitude, pinned.longitude);
      if (!mounted) return;
      Navigator.of(context).pop(
        PickedLocation(
          latitude: pinned.latitude,
          longitude: pinned.longitude,
          street: resolved.street,
          neighborhood: resolved.neighborhood,
          city: resolved.city,
          region: resolved.region,
        ),
      );
    } on PlaceLookupException {
      if (!mounted) return;
      Navigator.of(context).pop(PickedLocation(latitude: pinned.latitude, longitude: pinned.longitude));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = LocationPickerStrings.of(context);
    final places = widget.placeService;

    return Scaffold(
      appBar: AmansiAppBar(title: widget.title),
      body: Column(
        children: [
          if (places != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.s),
              child: AmansiSearchBar(
                hintText: strings.searchHint,
                controller: _searchController,
                onChanged: (query) => _onQueryChanged(places, query),
                autofocus: true,
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: _buildMapArea(context, strings)),
                Positioned(
                  right: AmansiSpacing.m,
                  bottom: AmansiSpacing.m,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AmansiColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))],
                    ),
                    child: AmansiTappable(
                      onTap: _useCurrentPosition,
                      child: const Padding(
                        padding: EdgeInsets.all(AmansiSpacing.s),
                        child: AmansiIcon(AmansiIcons.myLocation, color: AmansiColors.primary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildBottomPanel(strings, places),
        ],
      ),
    );
  }

  Widget _buildBottomPanel(LocationPickerStrings strings, PlaceAutocompleteService? places) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 280),
      decoration: const BoxDecoration(
        boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, -2))],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: ColoredBox(
          color: AmansiColors.surface,
          child: SafeArea(
            top: false,
            child: places != null && _predictions.isNotEmpty
                ? ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
                    itemCount: _predictions.length,
                    separatorBuilder: (context, index) => const AmansiDivider(),
                    itemBuilder: (context, index) {
                      final prediction = _predictions[index];
                      return AmansiListTile(
                        leading: const AmansiIcon(AmansiIcons.place, color: AmansiColors.primary),
                        title: Text(prediction.description),
                        onTap: () => _selectPrediction(places, prediction),
                      );
                    },
                  )
                : Padding(
                    padding: const EdgeInsets.all(AmansiSpacing.m),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AmansiSpacing.s,
                      children: [
                        if (_searchError case final error?)
                          Text(error, style: const TextStyle(color: AmansiColors.danger)),
                        AmansiButton(label: strings.useThisLocation, onPressed: _confirmPinnedLocation),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget? _statusBanner(LocationPickerStrings strings) {
    if (!widget.autoLocate) return null;
    if (!_serviceEnabled) {
      return LocationBanner(icon: AmansiIcons.locationOff, message: strings.gpsDisabled);
    }
    switch (_permission) {
      case LocationPermissionStatus.notRequested:
      case LocationPermissionStatus.denied:
        return LocationBanner(
          icon: AmansiIcons.locationOn,
          message: strings.permissionReason,
          actionLabel: strings.tryAgain,
          onAction: _requestPermission,
        );
      case LocationPermissionStatus.deniedForever:
        return LocationBanner(
          icon: AmansiIcons.locationOff,
          message: strings.permissionReason,
          actionLabel: strings.openSettings,
          onAction: _locationService.openAppSettings,
        );
      case LocationPermissionStatus.granted:
        if (_resolvingGps) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        if (_locationUnavailable) {
          return LocationBanner(
            icon: AmansiIcons.error,
            message: strings.locationUnavailable,
            actionLabel: strings.tryAgain,
            onAction: _useCurrentPosition,
          );
        }
        return null;
    }
  }

  Widget _buildMapArea(BuildContext context, LocationPickerStrings strings) {
    final map = (widget.mapBuilder ?? _defaultMapBuilder)(_center, _onPinMoved);
    final banner = _statusBanner(strings);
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
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 4))],
            ),
            child: Padding(padding: const EdgeInsets.all(AmansiSpacing.l), child: banner),
          ),
        ),
      ],
    );
  }

  Widget _defaultMapBuilder(LatLng center, ValueChanged<LatLng> onPinMoved) {
    return maps.GoogleMap(
      initialCameraPosition: maps.CameraPosition(target: maps.LatLng(center.latitude, center.longitude), zoom: 16),
      onMapCreated: (controller) {
        _mapController = controller;
        _moveCameraTo(_center);
      },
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
