import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/cache/json_cache.dart';
import '../domain/place.dart';
import '../domain/route.dart';

Place placeFrom(Map<String, dynamic> j) => Place(
      id: j['id'], nameAr: j['name_ar'], nameEn: j['name_en'], type: j['type'], lat: (j['lat'] as num).toDouble(), lng: (j['lng'] as num).toDouble(),
      parent: j['parent'] == null ? null : placeFrom(j['parent']), floor: j['floor'], directionsAr: j['directions_ar'], directionsEn: j['directions_en'],
      photoUrl: j['photo_url'], isVerified: j['is_verified'] ?? false);

Booth boothFrom(Map<String, dynamic> j) =>
    Booth(name: j['name'], lat: (j['lat'] as num).toDouble(), lng: (j['lng'] as num).toDouble(), description: j['description']);

RouteStep routeStepFrom(Map<String, dynamic> j) => RouteStep(
      start: StartPoint.values.byName(j['start_point']), isStepFree: j['is_step_free'], position: j['position'], titleAr: j['title_ar'], titleEn: j['title_en'], textAr: j['text_ar'], textEn: j['text_en'],
      landmarkAr: j['landmark_ar'], landmarkEn: j['landmark_en'], photoUrl: j['photo_url'], picture: StepPicture.values.byName(j['picture']), minutes: j['minutes'], isVerified: j['is_verified']);

class SupabasePlaces implements PlacesRepository {
  SupabasePlaces(this._db, this._cache);
  final SupabaseClient _db;
  final JsonCache _cache;
  @override
  Future<List<Place>> places() async =>
      [for (final j in await _cache.through('places', () => _db.from('locations').select('*, parent:parent_id(*)').order('name_ar'))) placeFrom(j)];

  @override
  Future<WalkRoutes> routes(String id) async => WalkRoutes([
        for (final j in await _cache.through('routes:$id', () => _db.from('route_steps').select().eq('location_id', id).order('position'))) routeStepFrom(j),
      ]);
}

class PhoneMaps implements MapsLauncher {
  const PhoneMaps();
  @override
  Future<bool> walkTo(double lat, double lng) async {
    for (final link in walkingLinks(lat, lng)) {
      try {
        // Apps only: a browser page is not a maps app.
        final mode = link.scheme == 'geo' ? LaunchMode.externalApplication : LaunchMode.externalNonBrowserApplication;
        if (await launchUrl(link, mode: mode)) return true;
      } catch (_) {
        // Try the next one.
      }
    }
    return false;
  }
}
