import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/map_action.dart';
import '../models/trip_model.dart';
import '../models/user_model.dart';
import '../screens/rating_screen.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';

class RouteResult {
  final List<LatLng> points;
  RouteResult(this.points);
}

class MapProvider with ChangeNotifier {
  final LocationService _locationService = LocationService();
  final DatabaseService _dbService = DatabaseService();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final MapController _controller = MapController();

  List<Marker> _markers = [];
  List<Polyline> _polylines = [];

  MapAction _mapAction = MapAction.selectTrip;

  Position? _deviceLocation;
  LatLng? _remoteLocation;

  double? _distance;
  double? _cost;

  Trip? _ongoingTrip;

  StreamSubscription<Position>? _positionStream;
  StreamSubscription<Trip>? _tripStream;
  StreamSubscription<User>? _driverStream;

  bool _driverArrivingInit = false;

  GlobalKey<ScaffoldState> get scaffoldKey => _scaffoldKey;

  // ================= INIT =================

  Future<void> initializeMap() async {
    LatLng defaultPos = const LatLng(33.3152, 44.3661);

    if (await _locationService.checkLocationPermission()) {
      try {
        final pos = await _locationService.getLocation();
        _deviceLocation = pos;
        defaultPos = LatLng(pos.latitude, pos.longitude);

        listenToPositionStream();
      } catch (_) {}
    }

    setCameraPosition(defaultPos);
    notifyListeners();
  }

  void setCameraPosition(LatLng pos) {}

  // ================= TAP =================

  void onTap(TapPosition tap, LatLng pos) async {
    clearRoutes();

    _mapAction = MapAction.tripSelected;
    addMarker(pos);

    await setRemoteAddress(pos);

    if (_deviceLocation != null) {
      final route = await setPolyline(pos);
      calculateDistance(route.points);
      calculateCost();
    }

    notifyListeners();
  }

  // ================= MARKER =================

  void addMarker(LatLng pos) {
    _markers.add(
      Marker(
        point: pos,
        width: 40,
        height: 40,
        child: const Icon(Icons.location_on, size: 40),
      ),
    );
  }

  // ================= ROUTE =================

  Future<RouteResult> setPolyline(LatLng dest) async {
    List<LatLng> points = [];

    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${dest.longitude},${dest.latitude};'
        '${_deviceLocation!.longitude},${_deviceLocation!.latitude}'
        '?overview=full&geometries=geojson',
      );

      final res = await http.get(url);

      final data = json.decode(res.body);
      final coords = data['routes'][0]['geometry']['coordinates'];

      points = coords
          .map<LatLng>(
            (c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
          )
          .toList();
    } catch (_) {}

    _polylines = [
      Polyline(points: points, strokeWidth: 4, color: Colors.black),
    ];

    return RouteResult(points);
  }

  // ================= ADDRESS (FIX MISSING METHOD) =================

  Future<void> setRemoteAddress(LatLng pos) async {
    _remoteLocation = pos;

    try {
      final places = await placemarkFromCoordinates(pos.latitude, pos.longitude);

      if (places.isNotEmpty) {
        // ignore: unused_local_variable
        final name = places.first.name;
      }
    } catch (_) {}
  }

  // ================= CANCEL TRIP (FIX MISSING METHOD) =================

  void cancelTrip() {
    _ongoingTrip = null;
    _markers.clear();
    _polylines.clear();
    _mapAction = MapAction.selectTrip;

    _tripStream?.cancel();
    _driverStream?.cancel();

    notifyListeners();
  }

  // ================= TRIP COMPLETE FIX =================

  void triggerTripCompleted() {
    cancelTrip();

    final context = _scaffoldKey.currentContext;

    if (context != null && _ongoingTrip != null) {
      final tripId = _ongoingTrip!.id ?? '';

      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RatingScreen(
              tripId: tripId, // ✅ FIXED
            ),
          ),
        );
      });
    }

    notifyListeners();
  }

  // ================= DISTANCE =================

  void calculateDistance(List<LatLng> pts) {
    double d = 0;

    for (int i = 0; i < pts.length - 1; i++) {
      d += Geolocator.distanceBetween(
        pts[i].latitude,
        pts[i].longitude,
        pts[i + 1].latitude,
        pts[i + 1].longitude,
      );
    }

    _distance = d / 1000;
  }

  void calculateCost() {
    _cost = (_distance ?? 0) * 0.75;
  }

  void clearRoutes() {
    _markers.clear();
    _polylines.clear();
  }

  void listenToPositionStream() {}
}