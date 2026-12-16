import 'dart:math';

import 'package:geolocator/geolocator.dart';

/// GPS service for sorting shops by distance.
///
/// ponytail: Haversine + permission handling only; no map/radius in MVP.
class LocationService {
  bool _locationDenied = false;
  bool _locationGranted = false;

  bool get locationDenied => _locationDenied;
  bool get locationGranted => _locationGranted;

  Future<bool> requestPermission() async {
    if (_locationGranted) return true;
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _locationDenied = true;
        return false;
      }
      _locationGranted = true;
      return true;
    } catch (_) {
      _locationDenied = true;
      return false;
    }
  }

  /// Returns current position or null on any failure.
  Future<Position?> getCurrentPosition() async {
    if (!await requestPermission()) return null;
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 10),
        ),
      );
      return pos;
    } catch (_) {
      return null;
    }
  }

  /// Haversine distance in km between two lat/lng points.
  static double haversineKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const r = 6371.0; // earth radius km
    final dLat = _degToRad(lat2 - lat1);
    final dLng = _degToRad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  static double _degToRad(double deg) => deg * pi / 180.0;

  /// Sort a list of shop maps by distance to a given position.
  static List<Map<String, dynamic>> sortByDistance(
    List<Map<String, dynamic>> shops,
    double? lat,
    double? lng,
  ) {
    if (lat == null || lng == null) return shops;
    final sorted = List<Map<String, dynamic>>.from(shops)
      ..sort((a, b) {
        final da = haversineKm(
          lat,
          lng,
          (a['lat'] as num).toDouble(),
          (a['lng'] as num).toDouble(),
        );
        final db_ = haversineKm(
          lat,
          lng,
          (b['lat'] as num).toDouble(),
          (b['lng'] as num).toDouble(),
        );
        return da.compareTo(db_);
      });
    return sorted;
  }

  static String formatDistance(double km) =>
      km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km';
}
