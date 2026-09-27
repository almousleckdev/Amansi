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
