import 'dart:convert';

import 'package:http/http.dart' as http;

enum PlaceType { health, police, fire, evacuation, water }

class Place {
  final String name;
  final PlaceType type;
  final double lat;
  final double lon;
  final String? phone;
  final String source;

  const Place(
    this.name,
    this.type,
    this.lat,
    this.lon,
    this.phone,
    this.source,
  );
}

class PlacesService {
  // Remembers results so we don't hit the free server repeatedly
  static final Map<String, List<Place>> _cache = {};

  static PlaceType? _typeFor(Map tags) {
    switch (tags['amenity']) {
      case 'hospital':
      case 'clinic':
        return PlaceType.health;
      case 'police':
        return PlaceType.police;
      case 'fire_station':
        return PlaceType.fire;
    }
    return null;
  }

  static String _fallbackName(PlaceType t) {
    switch (t) {
      case PlaceType.health:
        return 'Health facility';
      case PlaceType.police:
        return 'Police station';
      case PlaceType.fire:
        return 'Fire station';
      case PlaceType.evacuation:
        return 'Evacuation center';
      case PlaceType.water:
        return 'Water station';
    }
  }

  static Future<List<Place>> fetchNearby(
    double lat,
    double lon, {
    int radius = 5000,
  }) async {
    final key = '${lat.toStringAsFixed(2)},${lon.toStringAsFixed(2)},$radius';
    if (_cache.containsKey(key)) return _cache[key]!;

    final query =
        '[out:json][timeout:25];('
        'nwr["amenity"="hospital"](around:$radius,$lat,$lon);'
        'nwr["amenity"="clinic"](around:$radius,$lat,$lon);'
        'nwr["amenity"="police"](around:$radius,$lat,$lon);'
        'nwr["amenity"="fire_station"](around:$radius,$lat,$lon);'
        ');out center tags;';

    final res = await http.post(
      Uri.parse('https://overpass-api.de/api/interpreter'),
      body: {'data': query},
    );
    if (res.statusCode != 200) {
      throw Exception('Map data request failed (${res.statusCode}).');
    }

    final elements = jsonDecode(utf8.decode(res.bodyBytes))['elements'] as List;
    final places = <Place>[];

    for (final e in elements) {
      final tags = (e['tags'] as Map?) ?? {};
      final type = _typeFor(tags);
      if (type == null) continue;

      final center = e['center'];
      final plat = (e['lat'] ?? center?['lat']) as num?;
      final plon = (e['lon'] ?? center?['lon']) as num?;
      if (plat == null || plon == null) continue;

      places.add(
        Place(
          (tags['name'] ?? _fallbackName(type)).toString(),
          type,
          plat.toDouble(),
          plon.toDouble(),
          (tags['phone'] ?? tags['contact:phone'])?.toString(),
          'OpenStreetMap',
        ),
      );
    }

    _cache[key] = places;
    return places;
  }
}
