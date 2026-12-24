import 'route.dart';

class Place {
  const Place({required this.id, required this.nameAr, required this.nameEn, required this.type, required this.lat, required this.lng,
    this.parent, this.floor, this.directionsAr, this.directionsEn, this.photoUrl, this.isVerified = false});
  final String id, nameAr, nameEn, type;
  final double lat, lng;
  final Place? parent;
  final String? floor, directionsAr, directionsEn, photoUrl;
  final bool isVerified;
  String name(String lang) => lang == 'ar' ? nameAr : nameEn;

  /// Written steps, one per line.
  List<String> steps(String lang) =>
      ((lang == 'ar' ? directionsAr : directionsEn) ?? '').split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
}

class Booth {
  const Booth({required this.name, required this.lat, required this.lng, this.description});
  final String name;
  final double lat, lng;
  final String? description;
}

abstract interface class PlacesRepository {
  Future<List<Place>> places();

  /// Written routes to a place. Kept on the phone once opened, so they work offline.
  Future<WalkRoutes> routes(String placeId);
}

abstract interface class MapsLauncher {
  /// False when the phone has no app that can show directions.
  Future<bool> walkTo(double lat, double lng);
}

/// Links to try, best first: Google Maps walking directions, then any maps app.
List<Uri> walkingLinks(double lat, double lng) => [
      Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=walking'),
      Uri.parse('geo:$lat,$lng?q=$lat,$lng'),
    ];
