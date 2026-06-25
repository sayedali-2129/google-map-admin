import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Represents a geofenced delivery zone.
class DeliveryZone {
  final String id;
  final String name;
  final List<LatLng> points;
  final Color color;

  DeliveryZone({
    required this.id,
    required this.name,
    required this.points,
    required this.color,
  });

  /// Creates a copy of this delivery zone with modified parameters.
  DeliveryZone copyWith({
    String? id,
    String? name,
    List<LatLng>? points,
    Color? color,
  }) {
    return DeliveryZone(
      id: id ?? this.id,
      name: name ?? this.name,
      points: points ?? this.points,
      color: color ?? this.color,
    );
  }
}
