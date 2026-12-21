import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/local_places.dart';
import '../services/location_service.dart';
import '../services/places_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';

class _MapData {
  final LatLng me;
  final List<Place> places;
  final String? warning;

  const _MapData(this.me, this.places, this.warning);
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  late Future<_MapData> _future;
  final Set<PlaceType> _selected = PlaceType.values.toSet();

  static const Map<PlaceType, String> _labels = {
    PlaceType.health: 'Health',
    PlaceType.police: 'Police',
    PlaceType.fire: 'Fire',
    PlaceType.evacuation: 'Evacuation',
    PlaceType.water: 'Water',
  };

  static const Map<PlaceType, IconData> _icons = {
    PlaceType.health: Icons.local_hospital,
    PlaceType.police: Icons.local_police,
    PlaceType.fire: Icons.fire_truck,
    PlaceType.evacuation: Icons.home_work,
    PlaceType.water: Icons.water_drop,
  };

  static const Map<PlaceType, Color> _colors = {
    PlaceType.health: Colors.red,
    PlaceType.police: Colors.indigo,
    PlaceType.fire: Colors.deepOrange,
    PlaceType.evacuation: Colors.green,
    PlaceType.water: Colors.blue,
  };

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_MapData> _load() async {
    final pos = await LocationService.getPosition();
    final me = LatLng(pos.latitude, pos.longitude);

    var places = <Place>[...localPlaces];
    String? warning;
    try {
      final nearby = await PlacesService.fetchNearby(
        pos.latitude,
        pos.longitude,
      );
      places = [...nearby, ...localPlaces];
    } catch (_) {
      warning =
          'Could not load OpenStreetMap places. Showing the local list only.';
    }
    return _MapData(me, places, warning);
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _openLocationSettings(Object? error) async {
    if (error is LocationAccessException) {
      final opened = error.permanentlyDenied
          ? await LocationService.openAppSettings()
          : error.locationServicesDisabled
          ? await LocationService.openSettings()
          : false;
      if (opened) return;
    }
    _retry();
  }

  Future<void> _call(String phone) async {
    try {
      await launchUrl(Uri(scheme: 'tel', path: phone));
    } catch (_) {}
  }

  Future<void> _directions(Place p) async {
    try {
      await launchUrl(
        Uri.parse(
          'https://www.google.com/maps/dir/?api=1&destination=${p.lat},${p.lon}',
        ),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
  }

  void _showPlace(Place p, LatLng me) {
    final meters = Geolocator.distanceBetween(
      me.latitude,
      me.longitude,
      p.lat,
      p.lon,
    );
    final distance = meters >= 1000
        ? '${(meters / 1000).toStringAsFixed(1)} km away'
        : '${meters.round()} m away';
    final color = _colors[p.type]!;
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: _icons[p.type]!,
                    color: color,
                    size: 46,
                    radius: 14,
                    iconSize: 24,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      p.name,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  RiskPill(
                    label: _labels[p.type]!,
                    color: color,
                    compact: true,
                  ),
                  const SizedBox(width: 8),
                  Text(distance, style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Source: ${p.source}',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
              if (p.source == 'OpenStreetMap')
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'Volunteer-edited map data. It may be incomplete or outdated, so confirm before going.',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (p.phone != null && p.phone!.isNotEmpty) ...[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _call(p.phone!),
                        icon: const Icon(Icons.call, size: 18),
                        label: const Text('Call'),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _directions(p),
                      icon: const Icon(Icons.directions, size: 18),
                      label: const Text('Directions'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HeatScreen(
      title: 'Nearby Help Map',
      subtitle: 'Hospitals, responders, and water points',
      child: FutureBuilder<_MapData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const HeatLoading(message: 'Locating nearby help');
          }
          if (snapshot.hasError) {
            return HeatMessage(
              icon: Icons.location_off_outlined,
              title: 'Location unavailable',
              message: snapshot.error is LocationAccessException
                  ? (snapshot.error! as LocationAccessException).message
                  : 'Could not get your location. Check location permission and try again.',
              action: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (snapshot.error is LocationAccessException &&
                      ((snapshot.error! as LocationAccessException)
                              .permanentlyDenied ||
                          (snapshot.error! as LocationAccessException)
                              .locationServicesDisabled))
                    OutlinedButton.icon(
                      onPressed: () => _openLocationSettings(snapshot.error),
                      icon: const Icon(Icons.settings_outlined),
                      label: const Text('Location settings'),
                    ),
                  FilledButton(
                    onPressed: _retry,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!;
          final visible = data.places
              .where((p) => _selected.contains(p.type))
              .toList();

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(initialCenter: data.me, initialZoom: 14),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.elnino_prep',
                  ),
                  MarkerLayer(
                    markers: [
                      ...visible.map(
                        (p) => Marker(
                          point: LatLng(p.lat, p.lon),
                          width: 44,
                          height: 44,
                          child: GestureDetector(
                            onTap: () => _showPlace(p, data.me),
                            child: Icon(
                              _icons[p.type],
                              color: _colors[p.type],
                              size: 36,
                            ),
                          ),
                        ),
                      ),
                      Marker(
                        point: data.me,
                        width: 48,
                        height: 48,
                        child: const Icon(
                          Icons.my_location,
                          color: Colors.blue,
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('© OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              Positioned(
                top: 8,
                left: 8,
                right: 8,
                child: GlassSurface(
                  borderRadius: BorderRadius.circular(16),
                  blurSigma: 14,
                  child: SizedBox(
                    height: 48,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Row(
                        children: PlaceType.values.map((t) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              avatar: Icon(
                                _icons[t],
                                size: 18,
                                color: _colors[t],
                              ),
                              label: Text(_labels[t]!),
                              selected: _selected.contains(t),
                              onSelected: (v) {
                                setState(() {
                                  if (v) {
                                    _selected.add(t);
                                  } else {
                                    _selected.remove(t);
                                  }
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
              if (data.warning != null)
                Positioned(
                  top: 64,
                  left: 8,
                  right: 8,
                  child: GlassSurface(
                    borderRadius: BorderRadius.circular(13),
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cloud_off_outlined,
                            size: 17,
                            color: AppColors.warningAmber,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              data.warning!,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 10,
                bottom: 18,
                child: GlassSurface(
                  borderRadius: BorderRadius.circular(12),
                  blurSigma: 12,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    child: Text(
                      '${visible.length} places shown',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 14,
                bottom: 22,
                child: FloatingActionButton.small(
                  tooltip: 'Center on my location',
                  onPressed: () => _mapController.move(data.me, 14),
                  child: const Icon(Icons.my_location_rounded),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
