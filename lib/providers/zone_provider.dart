import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:maps_toolkit/maps_toolkit.dart' as mp_toolkit;
import '../models/zone_model.dart';

/// Provider for managing delivery zones and checking geofence logic.
class ZoneProvider with ChangeNotifier {
  // Saved delivery zones list
  final List<DeliveryZone> _zones = [];

  // Currently drawing points for a new zone in the Admin view
  final List<gmaps.LatLng> _currentDrawingPoints = [];

  // Active testing location for checking deliverability in the User view
  gmaps.LatLng? _testLocation;

  // The zone that contains the test location, if any
  DeliveryZone? _matchingZone;

  // Verification outcome (null = not checked, true = deliverable, false = out of range)
  bool? _isDeliverable;

  // Getters
  List<DeliveryZone> get zones => List.unmodifiable(_zones);
  List<gmaps.LatLng> get currentDrawingPoints => List.unmodifiable(_currentDrawingPoints);
  gmaps.LatLng? get testLocation => _testLocation;
  DeliveryZone? get matchingZone => _matchingZone;
  bool? get isDeliverable => _isDeliverable;

  /// Add a point to the current drawing polygon
  void addDrawingPoint(gmaps.LatLng point) {
    _currentDrawingPoints.add(point);
    notifyListeners();
  }

  /// Undo the last added point in the drawing polygon
  void undoLastDrawingPoint() {
    if (_currentDrawingPoints.isNotEmpty) {
      _currentDrawingPoints.removeLast();
      notifyListeners();
    }
  }

  /// Clear the current drawing polygon
  void clearDrawing() {
    _currentDrawingPoints.clear();
    notifyListeners();
  }

  /// Save the current drawing polygon as a new DeliveryZone
  bool saveCurrentDrawing(String name, Color color) {
    if (_currentDrawingPoints.length < 3) return false;

    final newZone = DeliveryZone(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      points: List.from(_currentDrawingPoints),
      color: color,
    );

    _zones.add(newZone);
    _currentDrawingPoints.clear();

    // Recheck test location if one is active, in case the new zone covers it
    if (_testLocation != null) {
      _checkLocation(_testLocation!);
    }

    notifyListeners();
    return true;
  }

  /// Delete a saved delivery zone by its ID
  void deleteZone(String id) {
    _zones.removeWhere((zone) => zone.id == id);
    
    // Recheck the current test location in case the deleted zone was the matching one
    if (_testLocation != null) {
      _checkLocation(_testLocation!);
    }
    
    notifyListeners();
  }

  /// Set the active test location and check if it falls inside any delivery zone
  void setTestLocation(gmaps.LatLng location) {
    _testLocation = location;
    _checkLocation(location);
    notifyListeners();
  }

  /// Clear the test location and results
  void clearTestLocation() {
    _testLocation = null;
    _isDeliverable = null;
    _matchingZone = null;
    notifyListeners();
  }

  /// Internal point-in-polygon logic using maps_toolkit
  void _checkLocation(gmaps.LatLng location) {
    final toolkitPoint = mp_toolkit.LatLng(location.latitude, location.longitude);
    
    _matchingZone = null;
    _isDeliverable = false;

    for (final zone in _zones) {
      final toolkitPolygonPoints = zone.points
          .map((p) => mp_toolkit.LatLng(p.latitude, p.longitude))
          .toList();

      // Check if location is inside the polygon using maps_toolkit containsLocation
      final isInside = mp_toolkit.PolygonUtil.containsLocation(
        toolkitPoint,
        toolkitPolygonPoints,
        true, // geodesic calculation for accuracy on spheres
      );

      if (isInside) {
        _matchingZone = zone;
        _isDeliverable = true;
        break; // Stop at first matching zone
      }
    }
  }

  /// Populate with mock zones for demonstration purposes
  void loadDemoZones() {
    if (_zones.isNotEmpty) return;

    // A sample zone around San Francisco center
    _zones.add(
      DeliveryZone(
        id: 'demo-sf-1',
        name: 'Downtown Core Zone',
        points: const [
          gmaps.LatLng(37.7885, -122.4180),
          gmaps.LatLng(37.7950, -122.4010),
          gmaps.LatLng(37.7850, -122.3920),
          gmaps.LatLng(37.7780, -122.4080),
        ],
        color: const Color(0xFFFF5252), // Vibrant Coral Red
      ),
    );

    // Another sample zone around Mission District
    _zones.add(
      DeliveryZone(
        id: 'demo-sf-2',
        name: 'Mission / SOMA Outer Zone',
        points: const [
          gmaps.LatLng(37.7780, -122.4180),
          gmaps.LatLng(37.7720, -122.4000),
          gmaps.LatLng(37.7550, -122.4050),
          gmaps.LatLng(37.7600, -122.4250),
        ],
        color: const Color(0xFF3F51B5), // Deep Indigo
      ),
    );

    notifyListeners();
  }
}
