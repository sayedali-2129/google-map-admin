import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/zone_provider.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  GoogleMapController? _mapController;
  final TextEditingController _nameController = TextEditingController();
  Color _selectedColor = const Color(0xFFFF5252); // Default red

  // Default camera position: San Francisco center
  static const CameraPosition _initialCamera = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 13,
  );

  // List of pre-defined premium colors for zones
  final List<Color> _availableColors = const [
    Color(0xFFFF5252), // Vibrant Coral Red
    Color(0xFF3F51B5), // Deep Indigo
    Color(0xFF00B0FF), // Neon Blue
    Color(0xFF00E676), // Emerald Green
    Color(0xFFFFD600), // Amber Yellow
    Color(0xFFE040FB), // Magenta Purple
  ];

  // Custom dark map style for premium styling
  final String _darkMapStyle = jsonEncode([
    {
      "elementType": "geometry",
      "stylers": [
        {"color": "#111827"} // slate 900
      ]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [
        {"color": "#9ca3af"} // slate 400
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
        {"color": "#374151"} // slate 700
      ]
    },
    {
      "featureType": "poi",
      "elementType": "geometry",
      "stylers": [
        {"color": "#1f2937"} // slate 800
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
        {"color": "#6b7280"} // slate 500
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
        {"color": "#0b0f19"} // Deep ocean blue-black
      ]
    }
  ]);

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _mapController?.setMapStyle(_darkMapStyle);
  }

  /// Centers the camera on a specific LatLng
  void _focusOnLocation(LatLng position) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: position, zoom: 14.5),
      ),
    );
  }

  /// Displays the dialog to save a geofence
  void _showSaveDialog(ZoneProvider provider) {
    _nameController.clear();
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: const Color(0xFF1F2937),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFF374151)),
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Save Delivery Zone',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This zone will be instantly active for geofence validation.',
                      style: GoogleFonts.inter(
                        color: Colors.grey[400],
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Zone Name Input
                    TextField(
                      controller: _nameController,
                      style: GoogleFonts.inter(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Zone Name',
                        labelStyle: GoogleFonts.inter(color: Colors.grey[400]),
                        hintText: 'e.g. West Portal Area',
                        hintStyle: GoogleFonts.inter(color: Colors.grey[600]),
                        fillColor: const Color(0xFF111827),
                        filled: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF374151)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Color Picker
                    Text(
                      'Choose Zone Theme Color',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: _availableColors.map((color) {
                        final isSelected = _selectedColor == color;
                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              _selectedColor = color;
                            });
                          },
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? Colors.white : Colors.transparent,
                                width: 3,
                              ),
                              boxShadow: [
                                if (isSelected)
                                  BoxShadow(
                                    color: color.withOpacity(0.5),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 28),
                    // Action Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.inter(color: Colors.grey[400]),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          onPressed: () {
                            if (_nameController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter a zone name')),
                              );
                              return;
                            }
                            final name = _nameController.text.trim();
                            final success = provider.saveCurrentDrawing(name, _selectedColor);
                            if (success) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: const Color(0xFF10B981),
                                  behavior: SnackBarBehavior.floating,
                                  content: Text('Zone "$name" saved and activated!'),
                                ),
                              );
                            }
                          },
                          child: Text(
                            'Save Zone',
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ZoneProvider>(context);

    // Prepare polygons representation on Google Map
    final Set<Polygon> polygons = {};

    // 1. Add saved zones
    for (final zone in provider.zones) {
      polygons.add(
        Polygon(
          polygonId: PolygonId(zone.id),
          points: zone.points,
          fillColor: zone.color.withOpacity(0.2),
          strokeColor: zone.color,
          strokeWidth: 2,
        ),
      );
    }

    // 2. Add currently drawing zone if points are ready
    if (provider.currentDrawingPoints.isNotEmpty) {
      polygons.add(
        Polygon(
          polygonId: const PolygonId('currently_drawing'),
          points: provider.currentDrawingPoints,
          fillColor: Colors.amber.withOpacity(0.15),
          strokeColor: Colors.amber,
          strokeWidth: 2,
          geodesic: true,
        ),
      );
    }

    // Prepare markers/points representation for drawing handles
    final Set<Marker> markers = {};
    for (int i = 0; i < provider.currentDrawingPoints.length; i++) {
      final point = provider.currentDrawingPoints[i];
      markers.add(
        Marker(
          markerId: MarkerId('draw_point_$i'),
          position: point,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
          infoWindow: InfoWindow(title: 'Vertex ${i + 1}'),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // The Google Map
          GoogleMap(
            initialCameraPosition: _initialCamera,
            onMapCreated: _onMapCreated,
            onTap: (point) {
              provider.addDrawingPoint(point);
            },
            polygons: polygons,
            markers: markers,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: true,
          ),

          // Floating Draw controls
          Positioned(
            top: 20,
            left: 20,
            child: _buildDrawingControlCard(provider),
          ),

          // Floating Saved Zones panel (desktop only)
          Positioned(
            top: 20,
            right: 20,
            bottom: 20,
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (MediaQuery.of(context).size.width >= 1000) {
                  return _buildSavedZonesCard(provider);
                }
                return const SizedBox.shrink();
              },
            ),
          ),

          // Drawer / floating trigger for saved zones on smaller screens
          Positioned(
            bottom: 20,
            left: 20,
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (MediaQuery.of(context).size.width < 1000 && provider.zones.isNotEmpty) {
                  return FloatingActionButton.extended(
                    backgroundColor: const Color(0xFF1F2937),
                    foregroundColor: Colors.white,
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: const Color(0xFF111827),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        builder: (context) {
                          return Container(
                            padding: const EdgeInsets.all(20),
                            child: _buildSavedZonesList(provider, isDrawer: true),
                          );
                        },
                      );
                    },
                    icon: const Icon(Icons.list),
                    label: Text('Saved Zones (${provider.zones.length})'),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawingControlCard(ZoneProvider provider) {
    final pointsCount = provider.currentDrawingPoints.length;
    final canSave = pointsCount >= 3;

    return Container(
      width: 320,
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
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.edit_location_alt,
                  color: Colors.amber,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Geofence Editor',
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
            'Tap on the map to place boundary points. Connect at least 3 vertices to save a delivery zone.',
            style: GoogleFonts.inter(
              color: Colors.grey[400],
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          // Active state details
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1F2937),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Placed Vertices:',
                  style: GoogleFonts.inter(
                    color: Colors.grey[400],
                    fontSize: 12,
                  ),
                ),
                Text(
                  '$pointsCount',
                  style: GoogleFonts.outfit(
                    color: pointsCount > 0 ? Colors.amber : Colors.grey[600],
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Control Actions Row
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey[300],
                    side: const BorderSide(color: Color(0xFF374151)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: pointsCount > 0 ? provider.undoLastDrawingPoint : null,
                  icon: const Icon(Icons.undo, size: 16),
                  label: const Text('Undo'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF43F5E),
                    side: BorderSide(
                      color: pointsCount > 0 ? const Color(0xFFFF5252).withOpacity(0.3) : const Color(0xFF374151),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: pointsCount > 0 ? provider.clearDrawing : null,
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Clear'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Save Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                disabledBackgroundColor: const Color(0xFF1F2937),
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.grey[600],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: canSave ? () => _showSaveDialog(provider) : null,
              icon: const Icon(Icons.cloud_upload_outlined, size: 16),
              label: Text(
                'Save Delivery Zone',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedZonesCard(ZoneProvider provider) {
    return Container(
      width: 320,
      decoration: BoxDecoration(
        color: const Color(0xDC111827),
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
      child: _buildSavedZonesList(provider),
    );
  }

  Widget _buildSavedZonesList(ZoneProvider provider, {bool isDrawer = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.layers,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Saved Zones',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF1F2937),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${provider.zones.length}',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (provider.zones.isEmpty)
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.map_outlined,
                      color: Colors.grey[600],
                      size: 32,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No zones configured yet',
                      style: GoogleFonts.inter(
                        color: Colors.grey[500],
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Expanded(
            child: ListView.separated(
              itemCount: provider.zones.length,
              separatorBuilder: (context, index) => const Divider(color: Color(0xFF1F2937)),
              itemBuilder: (context, index) {
                final zone = provider.zones[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: zone.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  title: Text(
                    zone.name,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${zone.points.length} vertices',
                    style: GoogleFonts.inter(
                      color: Colors.grey[500],
                      fontSize: 11,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.gps_fixed, size: 16),
                        color: Colors.grey[400],
                        tooltip: 'Focus Zone',
                        onPressed: () {
                          if (isDrawer) Navigator.pop(context);
                          _focusOnLocation(zone.points.first);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 16),
                        color: const Color(0xFFFF5252),
                        tooltip: 'Delete Zone',
                        onPressed: () {
                          provider.deleteZone(zone.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Zone "${zone.name}" deleted.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
