import 'dart:async';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class LocationException implements Exception {
  final String message;
  final bool openSettings;
  LocationException(this.message, {this.openSettings = false});
}

class Clinic {
  final String name;
  final double lat, lon, distanceM;
  final String? address;
  final String? phone;
  const Clinic(this.name, this.lat, this.lon, this.distanceM, this.address, this.phone);

  String get distanceLabel => distanceM < 1000 ? '${distanceM.round()} m' : '${(distanceM / 1000).toStringAsFixed(1)} km';
}

/// Real veterinary clinics from OpenStreetMap (Overpass API). No ratings are
/// available from this source, so none are shown.
class ClinicService {
  static Future<Position> locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationException('Location is turned off on this phone. Turn it on and try again.');
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied) {
      throw LocationException('Location permission was not allowed, so clinics near you cannot be shown.');
    }
    if (perm == LocationPermission.deniedForever) {
      throw LocationException('Location permission is blocked. Allow it in the app settings to see nearby clinics.', openSettings: true);
    }
    try {
      return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium, timeLimit: const Duration(seconds: 15));
    } on TimeoutException {
      throw LocationException('Could not get your location. Move to an open area and try again.');
    }
  }

  static Future<List<Clinic>> nearby(Position p) async {
    for (final radius in [8000, 25000]) {
      final list = await _query(p, radius);
      if (list.isNotEmpty) return list;
    }
    return [];
  }

  static Future<List<Clinic>> _query(Position p, int radius) async {
    final q = '[out:json][timeout:20];'
        '(node["amenity"="veterinary"](around:$radius,${p.latitude},${p.longitude});'
        'way["amenity"="veterinary"](around:$radius,${p.latitude},${p.longitude}););'
        'out center 60;';
    final res = await http
        .post(Uri.parse('https://overpass-api.de/api/interpreter'), headers: {'User-Agent': 'CatoCare/1.0 (student FYP app)'}, body: {'data': q})
        .timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) throw Exception('Clinic service returned ${res.statusCode}');
    final elements = (jsonDecode(res.body)['elements'] as List?) ?? const [];
    final out = <Clinic>[];
    for (final e in elements) {
      final tags = (e['tags'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
      final lat = (e['lat'] ?? e['center']?['lat']) as num?;
      final lon = (e['lon'] ?? e['center']?['lon']) as num?;
      if (lat == null || lon == null) continue;
      final parts = [tags['addr:housenumber'], tags['addr:street'], tags['addr:suburb'] ?? tags['addr:city']].whereType<String>().toList();
      out.add(Clinic(
        (tags['name'] as String?) ?? 'Veterinary clinic (name not listed)',
        lat.toDouble(),
        lon.toDouble(),
        Geolocator.distanceBetween(p.latitude, p.longitude, lat.toDouble(), lon.toDouble()),
        parts.isEmpty ? null : parts.join(', '),
        (tags['phone'] ?? tags['contact:phone']) as String?,
      ));
    }
    out.sort((a, b) => a.distanceM.compareTo(b.distanceM));
    return out.take(10).toList();
  }
}
