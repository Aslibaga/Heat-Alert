import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationAccessException implements Exception {
  const LocationAccessException({
    required this.message,
    this.locationServicesDisabled = false,
    this.permanentlyDenied = false,
  });

  final String message;
  final bool locationServicesDisabled;
  final bool permanentlyDenied;

  @override
  String toString() => message;
}

class LocationService {
  static final _geocoding = Geocoding();
  static final Map<String, String?> _cityCache = {};

  static Future<bool> isEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  static Future<LocationPermission> permission() {
    return Geolocator.checkPermission();
  }

  static Future<bool> openSettings() {
    return Geolocator.openLocationSettings();
  }

  static Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }

  static Future<Position> getPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const LocationAccessException(
        message: 'Location services are turned off.',
        locationServicesDisabled: true,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw LocationAccessException(
        message: permission == LocationPermission.deniedForever
            ? 'Location permission is permanently denied.'
            : 'Location permission was denied.',
        permanentlyDenied: permission == LocationPermission.deniedForever,
      );
    }

    Position? lastKnown;
    try {
      lastKnown = await Geolocator.getLastKnownPosition();
    } catch (_) {
      // Continue with a fresh location request when cached location is unavailable.
    }

    // A very recent cached position avoids making the first weather request
    // wait for a slow GPS fix, especially on emulators and indoors.
    final lastKnownIsUsable =
        lastKnown != null &&
        DateTime.now().difference(lastKnown.timestamp).inSeconds.abs() <= 1800;
    if (lastKnown != null &&
        DateTime.now().difference(lastKnown.timestamp).inSeconds.abs() <= 300) {
      return lastKnown;
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } on TimeoutException {
      if (lastKnownIsUsable) return lastKnown;
      rethrow;
    } catch (_) {
      if (lastKnownIsUsable) return lastKnown;
      rethrow;
    }
  }

  static Future<String?> getCityName(Position position) async {
    if (kIsWeb ||
        !{
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
        }.contains(defaultTargetPlatform)) {
      return null;
    }

    final key =
        '${position.latitude.toStringAsFixed(3)},'
        '${position.longitude.toStringAsFixed(3)}';
    if (_cityCache.containsKey(key)) return _cityCache[key];

    final placemarks = await _geocoding
        .placemarkFromCoordinates(position.latitude, position.longitude)
        .timeout(const Duration(seconds: 3));
    final city = cityNameFromPlacemarks(placemarks);
    _cityCache[key] = city;
    return city;
  }

  static String? cityNameFromPlacemarks(List<Placemark> placemarks) {
    for (final placemark in placemarks) {
      final city =
          [
                placemark.locality,
                placemark.subAdministrativeArea,
                placemark.administrativeArea,
              ]
              .whereType<String>()
              .map((value) => value.trim())
              .firstWhere((value) => value.isNotEmpty, orElse: () => '');
      if (city.isNotEmpty) {
        return city;
      }
    }
    return null;
  }
}
