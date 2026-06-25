import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/zone_provider.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  GoogleMapController? _mapController;
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();

  static const CameraPosition _initialCamera = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 13,
  );

  final String _darkMapStyle = jsonEncode([
    {
      "elementType": "geometry",
      "stylers": [
        {"color": "#111827"}
      ]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [
        {"color": "#9ca3af"}
      ]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [
        {"color": "#111827"}
      ]
    },
    {
      "featureType": "administrative",
      "elementType": "geometry.stroke",
      "stylers": [
        {"color": "#374151"}
      ]
    },
    {
      "featureType": "poi",
      "elementType": "geometry",
      "stylers": [
        {"color": "#1f2937"}
      ]
    },
    {
      "featureType": "poi",
      "elementType": "labels.text.fill",
      "stylers": [
        {"color": "#9ca3af"}
      ]
    },
    {
      "featureType": "road",
      "elementType": "geometry",
      "stylers": [
        {"color": "#1f2937"}
      ]
    },
    {
      "featureType": "road",
      "elementType": "geometry.stroke",
      "stylers": [
        {"color": "#111827"}
      ]
    },
    {
      "featureType": "road",
      "elementType": "labels.text.fill",
      "stylers": [
        {"color": "#6b7280"}
      ]
    },
    {
      "featureType": "transit",
      "elementType": "geometry",
      "stylers": [
        {"color": "#1f2937"}
      ]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [
        {"color": "#0b0f19"}
      ]
    }
  ]);

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _mapController?.setMapStyle(_darkMapStyle);
  }

  void _searchCoordinates(ZoneProvider provider) {
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());

    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid numeric latitude and longitude')),
      );
      return;
    }

    final queryPos = LatLng(lat, lng);
    provider.setTestLocation(queryPos);
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: queryPos, zoom: 15),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ZoneProvider>(context);

    // Build active polygons
    final Set<Polygon> polygons = provider.zones.map((zone) {
      return Polygon(
        polygonId: PolygonId(zone.id),
        points: zone.points,
        fillColor: zone.color.withOpacity(0.25),
        strokeColor: zone.color,
        strokeWidth: 2,
      );
    }).toSet();

    // Build query marker if set
    final Set<Marker> markers = {};
    if (provider.testLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('test_location_marker'),
          position: provider.testLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            provider.isDeliverable == true
                ? BitmapDescriptor.hueGreen
                : BitmapDescriptor.hueRose,
          ),
          infoWindow: InfoWindow(
            title: provider.isDeliverable == true
                ? 'Deliverable Point'
                : 'Non-Deliverable Point',
            snippet: '${provider.testLocation!.latitude.toStringAsFixed(4)}, ${provider.testLocation!.longitude.toStringAsFixed(4)}',
          ),
        ),
      );
    }

    // Sync input fields with map clicks
    if (provider.testLocation != null) {
      _latController.text = provider.testLocation!.latitude.toStringAsFixed(6);
      _lngController.text = provider.testLocation!.longitude.toStringAsFixed(6);
    }

    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            initialCameraPosition: _initialCamera,
            onMapCreated: _onMapCreated,
            onTap: (point) {
              provider.setTestLocation(point);
            },
            polygons: polygons,
            markers: markers,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: true,
          ),

          // Search and status checker card
          Positioned(
            top: 20,
            left: 20,
            child: _buildCheckerCard(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckerCard(ZoneProvider provider) {
    return Container(
      width: 340,
      decoration: BoxDecoration(
        color: const Color(0xDC111827), // Semi-transparent Slate
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF374151)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.indigo.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person_pin_circle,
                  color: Color(0xFF8B5CF6),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Geofence Validator',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Click anywhere on the map to test a location, or key in specific coordinates manually below.',
            style: GoogleFonts.inter(
              color: Colors.grey[400],
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          // Lat/Lng Manual Form Input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _latController,
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 13),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Latitude',
                    labelStyle: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12),
                    fillColor: const Color(0xFF1F2937),
                    filled: true,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF374151)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _lngController,
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 13),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Longitude',
                    labelStyle: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12),
                    fillColor: const Color(0xFF1F2937),
                    filled: true,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF374151)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Check Location Action Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () => _searchCoordinates(provider),
              icon: const Icon(Icons.search, size: 16),
              label: Text(
                'Verify Coordinates',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF374151)),
          const SizedBox(height: 10),
          // Result Box
          _buildResultDisplay(provider),
        ],
      ),
    );
  }

  Widget _buildResultDisplay(ZoneProvider provider) {
    if (provider.isDeliverable == null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2937).withOpacity(0.5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF374151).withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Icon(Icons.touch_app, color: Colors.grey[500], size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'No location checked yet.',
                style: GoogleFonts.inter(color: Colors.grey[400], fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }

    final isSuccess = provider.isDeliverable == true;
    final themeColor = isSuccess ? const Color(0xFF10B981) : const Color(0xFFF43F5E);
    final bgColor = isSuccess ? const Color(0xFF065F46).withOpacity(0.2) : const Color(0xFF991B1B).withOpacity(0.2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Result:',
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            GestureDetector(
              onTap: () {
                provider.clearTestLocation();
                _latController.clear();
                _lngController.clear();
              },
              child: Text(
                'Clear',
                style: GoogleFonts.inter(
                  color: Colors.grey[500],
                  fontSize: 12,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: themeColor.withOpacity(0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isSuccess ? Icons.check_circle : Icons.error,
                    color: themeColor,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isSuccess ? 'Deliverable!' : 'Out of Range',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isSuccess
                              ? 'Your location is covered by our "${provider.matchingZone?.name}" delivery service zone.'
                              : 'Sorry, we do not deliver to this location yet. Try testing a point closer to active zones.',
                          style: GoogleFonts.inter(
                            color: Colors.grey[300],
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (isSuccess) ...[
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: themeColor,
                          behavior: SnackBarBehavior.floating,
                          content: Text(
                            'Order initiated inside "${provider.matchingZone?.name}"!',
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
                    child: Text(
                      'Order from here',
                      style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
