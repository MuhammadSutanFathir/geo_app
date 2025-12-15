import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geo_app/data/model/location_history.dart';

class LocationService {
  Future<LocationHistory> getCurrentLocationForeground() async {
    final permission = await Geolocator.checkPermission();

    if (permission != LocationPermission.always) {
      throw Exception('Foreground location permission not granted');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    final placemark = (await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    )).first;

    return LocationHistory(
      date: DateTime.now().toIso8601String(),
      latitude: position.latitude,
      longitude: position.longitude,
      address: "${placemark.locality}, ${placemark.country}",
    );
  }

  Future<LocationHistory> getCurrentLocationBackground() async {
    final permission = await Geolocator.checkPermission();

    if (permission != LocationPermission.always) {
      throw Exception('Background location permission not granted');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    String address = '-';
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        address =
            "${p.locality ?? p.subAdministrativeArea}, ${p.country ?? ''}";
      }
    } catch (e) {
      address = '-';
    }

    return LocationHistory(
      date: DateTime.now().toIso8601String(),
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
    );
  }
}
