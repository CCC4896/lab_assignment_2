import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/fair_model.dart';

class LocationService {
  
  static Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Location services are disabled.';
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Permission denied';
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw 'Permission denied forever';
    }

    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  static Future<String> getAddressFromPosition(Position pos) async {
    List<Placemark> placemarks =
        await placemarkFromCoordinates(pos.latitude, pos.longitude);
    if (placemarks.isEmpty) return 'Unknown location';
    final place = placemarks.first;
    return '${place.street}, ${place.locality}';
  }

  static bool isAtFair(Position pos, Fair fair) {
    double distance = Geolocator.distanceBetween(
        pos.latitude, pos.longitude, fair.latitude, fair.longitude);
    return distance <= fair.radius;
  }
}