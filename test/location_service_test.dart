import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';

import 'package:elnino_prep/services/location_service.dart';

void main() {
  test('prefers locality when selecting a reverse-geocoded city', () {
    final city = LocationService.cityNameFromPlacemarks([
      const Placemark(
        locality: 'Sample City',
        subAdministrativeArea: 'Sample District',
        administrativeArea: 'Sample Province',
      ),
    ]);

    expect(city, 'Sample City');
  });

  test('falls back to broader administrative names', () {
    final municipality = LocationService.cityNameFromPlacemarks([
      const Placemark(subAdministrativeArea: 'Sample Municipality'),
    ]);
    final province = LocationService.cityNameFromPlacemarks([
      const Placemark(administrativeArea: 'Sample Province'),
    ]);

    expect(municipality, 'Sample Municipality');
    expect(province, 'Sample Province');
    expect(LocationService.cityNameFromPlacemarks(const []), isNull);
  });

  test('location access failures expose the appropriate settings action', () {
    const disabled = LocationAccessException(
      message: 'Location services are turned off.',
      locationServicesDisabled: true,
    );
    const permanentlyDenied = LocationAccessException(
      message: 'Location permission is permanently denied.',
      permanentlyDenied: true,
    );

    expect(disabled.locationServicesDisabled, isTrue);
    expect(disabled.permanentlyDenied, isFalse);
    expect(permanentlyDenied.permanentlyDenied, isTrue);
  });
}
