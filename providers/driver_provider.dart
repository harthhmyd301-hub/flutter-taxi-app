import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/trip_model.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';

/// Mirrors MapProvider but drives the experience from the driver's side:
/// broadcasts the driver's live location, listens for open trip requests,
/// and walks an accepted trip through its lifecycle (arrived -> started ->
/// reached destination -> completed).
class DriverProvider with ChangeNotifier {
  final LocationService _locationService = LocationService();
  final DatabaseService _dbService = DatabaseService();
  final MapController controller = MapController();

  LatLng? _cameraTarget;
  double _cameraZoom = 15;
  Position? _deviceLocation;
  StreamSubscription<Position>? _positionStream;
  StreamSubscription<List<Trip>>? _openTripsStream;
  List<Trip> _openTrips = [];
  Trip? _activeTrip;

  LatLng? get cameraTarget => _cameraTarget;
  double get cameraZoom => _cameraZoom;
  Position? get deviceLocation => _deviceLocation;
  List<Trip> get openTrips => _openTrips;
  Trip? get activeTrip => _activeTrip;

  List<Marker> get markers {
    if (_deviceLocation == null) return [];
    return [
      Marker(
        point: LatLng(_deviceLocation!.latitude, _deviceLocation!.longitude),
        width: 40,
        height: 40,
        child: const Icon(
          Icons.local_taxi,
          color: Colors.black87,
          size: 36,
        ),
      ),
    ];
  }

  Future<void> initialize() async {
    if (await _locationService.checkLocationPermission()) {
      try {
        _deviceLocation = await _locationService.getLocation();
        _cameraTarget = LatLng(
          _deviceLocation!.latitude,
          _deviceLocation!.longitude,
        );

        _broadcastLocation();
        _listenToDeviceLocation();
      } catch (error) {
        if (kDebugMode) {
          print('Driver location error: $error');
        }
      }
    }

    _cameraTarget ??= const LatLng(33.3152, 44.3661); // Baghdad fallback
    _listenToOpenTrips();

    notifyListeners();
  }

  void _listenToDeviceLocation() {
    _positionStream = _locationService.getRealtimeDeviceLocation().listen(
      (Position pos) {
        _deviceLocation = pos;
        _broadcastLocation();
        notifyListeners();
      },
    );
  }

  void _broadcastLocation() {
    final String? driverId = FirebaseAuth.instance.currentUser?.uid;
    if (driverId == null || _deviceLocation == null) return;

    _dbService.updateDriverLocation(
      driverId,
      _deviceLocation!.latitude,
      _deviceLocation!.longitude,
      _deviceLocation!.heading,
    );
  }

  void _listenToOpenTrips() {
    _openTripsStream = _dbService.getOpenTrips$().listen((List<Trip> trips) {
      _openTrips = trips;
      notifyListeners();
    });
  }

  Future<void> acceptTrip(Trip trip) async {
    final String? driverId = FirebaseAuth.instance.currentUser?.uid;
    if (driverId == null) return;

    await _dbService.acceptTrip(trip, driverId);
    _activeTrip = trip;
    _openTripsStream?.cancel();
    notifyListeners();
  }

  Future<void> markArrived() async {
    if (_activeTrip == null) return;
    _activeTrip!.arrived = true;
    await _dbService.updateTrip(_activeTrip!);
    notifyListeners();
  }

  Future<void> startTrip() async {
    if (_activeTrip == null) return;
    _activeTrip!.started = true;
    await _dbService.updateTrip(_activeTrip!);
    notifyListeners();
  }

  Future<void> markReachedDestination() async {
    if (_activeTrip == null) return;
    _activeTrip!.reachedDestination = true;
    await _dbService.updateTrip(_activeTrip!);
    notifyListeners();
  }

  Future<void> completeTrip() async {
    if (_activeTrip == null) return;
    _activeTrip!.tripCompleted = true;
    await _dbService.updateTrip(_activeTrip!);
    _activeTrip = null;
    _listenToOpenTrips();
    notifyListeners();
  }

  Future<void> cancelActiveTrip() async {
    if (_activeTrip == null) return;
    _activeTrip!.canceled = true;
    await _dbService.updateTrip(_activeTrip!);
    _activeTrip = null;
    _listenToOpenTrips();
    notifyListeners();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _openTripsStream?.cancel();
    super.dispose();
  }
}
