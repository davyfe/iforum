import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Locais {
  static const LatLng campusArapiraca = LatLng(-9.745411, -36.631326);
  static const LatLng campusPenedo = LatLng(-10.2897, -36.5838);
  static const LatLng campusNatal = LatLng(-5.804792955700983, -35.20504586516969);

  static LatLng buscarFixo(String local) {
    if (local.toLowerCase().contains('penedo')) return campusPenedo;
    if (local.toLowerCase().contains('natal')) return campusNatal;
    return campusArapiraca;
  }

  static Future<LatLng> buscar(String local) async {
    try {
      final Geocoding geocoding = Geocoding();
      List<Location> locations = await geocoding.locationFromAddress(local);
      return LatLng(locations[0].latitude, locations[0].longitude);
    } catch (_) {
      return buscarFixo(local);
    }
  }
}