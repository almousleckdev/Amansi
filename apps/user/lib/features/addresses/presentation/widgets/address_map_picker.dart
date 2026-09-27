import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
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
    this.autoLocate = true,
    this.locationService,
    required this.placeService,
    this.mapBuilder,
  });

  final LatLng initial;
  final ValueChanged<PickedLocation> onPicked;
  final bool autoLocate;
  final LocationService? locationService;
  final PlaceAutocompleteService placeService;
  final Widget Function(LatLng center, ValueChanged<LatLng> onPinMoved)?
  mapBuilder;

  @override
  State<AddressMapPicker> createState() => _AddressMapPickerState();
}

class _AddressMapPickerState extends State<AddressMapPicker> {
  late LatLng _center = widget.initial;
  LocationPermissionStatus _permission = LocationPermissionStatus.notRequested;
  bool _serviceEnabled = true;
  bool _resolvingGps = false;
  bool _locationUnavailable = false;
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
    if (widget.autoLocate &&
        enabled &&
        permission == LocationPermissionStatus.granted) {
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
      widget.onPicked(
        PickedLocation(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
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
      setState(() {
        _center = LatLng(
          latitude: resolved.latitude,
          longitude: resolved.longitude,
        );
        _predictions = const [];
        _searchError = null;
        _searchController.clear();
      });
      widget.onPicked(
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
    widget.onPicked(
      PickedLocation(latitude: point.latitude, longitude: point.longitude),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: l10n.searchAddressHint,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: _onQueryChanged,
        ),
        if (_searchError != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _searchError!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        if (_predictions.isNotEmpty)
          Column(
            children: _predictions
                .map(
                  (prediction) => ListTile(
                    title: Text(prediction.description),
                    onTap: () => _selectPrediction(prediction),
                  ),
                )
                .toList(),
          )
        else
          SizedBox(height: 260, child: _buildMapArea(context, l10n)),
      ],
    );
  }

  Widget? _statusBanner(AppLocalizations l10n) {
    if (!_serviceEnabled) {
      return Text(l10n.gpsDisabledMessage);
    }
    switch (_permission) {
      case LocationPermissionStatus.notRequested:
      case LocationPermissionStatus.denied:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.locationPermissionRationale, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            AmansiButton(
              label: l10n.tryAgainAction,
              onPressed: _requestPermission,
            ),
          ],
        );
      case LocationPermissionStatus.deniedForever:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.locationPermissionRationale, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            AmansiButton(
              label: l10n.openSettingsAction,
              onPressed: _locationService.openAppSettings,
            ),
          ],
        );
      case LocationPermissionStatus.granted:
        if (_resolvingGps) {
          return const CircularProgressIndicator.adaptive();
        }
        if (_locationUnavailable) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.locationUnavailableMessage),
              const SizedBox(height: 12),
              AmansiButton(
                label: l10n.tryAgainAction,
                onPressed: _useCurrentPosition,
              ),
            ],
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
          left: 16,
          right: 16,
          top: 16,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: Padding(padding: const EdgeInsets.all(12), child: banner),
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
