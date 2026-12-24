import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/cache/json_cache.dart';
import '../core/config/env.dart';
import '../core/providers.dart';
import '../core/widgets/ui.dart';
import '../features/absence/data/supabase_absence.dart';
import '../features/absence/presentation/providers.dart';
import '../features/admin/data/supabase_admin.dart';
import '../features/admin/presentation/providers.dart';
import '../features/auth/data/supabase_auth.dart';
import '../features/auth/presentation/providers.dart';
import '../features/campus_map/data/places_data.dart';
import '../features/campus_map/presentation/position.dart';
import '../features/campus_map/presentation/providers.dart';
import '../features/channels/data/supabase_channel.dart';
import '../features/channels/presentation/providers.dart';
import '../features/check_in/data/supabase_check_in.dart';
import '../features/check_in/presentation/providers.dart';
import '../features/events/data/supabase_events.dart';
import '../features/events/presentation/providers.dart';
import '../features/external_events/data/supabase_external.dart';
import '../features/external_events/presentation/providers.dart';
import '../features/notifications/data/push.dart';
import '../features/notifications/data/supabase_notifications.dart';
import '../features/notifications/presentation/providers.dart';
import '../features/organizer/data/attendance_pdf.dart';
import '../features/organizer/data/supabase_organizer.dart';
import '../features/organizer/presentation/providers.dart';
import '../features/points/data/supabase_points.dart';
import '../features/points/presentation/providers.dart';
import '../features/registration/data/supabase_registration.dart';
import '../features/registration/presentation/providers.dart';

/// The one place that joins screens to Supabase and to the phone.
/// To send points to the university later, replace [PaperSubmitter] here.
/// The on-device test passes its own [scanner], because an emulator has no code to look at.
List<Override> overrides(SupabaseClient db, SharedPreferences prefs, {Widget Function(void Function(String) onCode)? scanner}) => [
      prefsProvider.overrideWithValue(prefs),
      cacheProvider.overrideWith((_) => JsonCache(prefs, () => db.auth.currentUser?.id)),
      authRepositoryProvider.overrideWith((ref) => SupabaseAuth(db, ref.watch(cacheProvider))),
      eventsRepositoryProvider.overrideWith((ref) => SupabaseEvents(db, ref.watch(cacheProvider))),
      registrationRepositoryProvider.overrideWith((ref) => SupabaseRegistrations(db, ref.watch(cacheProvider))),
      externalRepositoryProvider.overrideWith((ref) => SupabaseExternal(db, ref.watch(cacheProvider))),
      placesRepositoryProvider.overrideWith((ref) => SupabasePlaces(db, ref.watch(cacheProvider))),
      channelRepositoryProvider.overrideWith((ref) => SupabaseChannel(db, ref.watch(cacheProvider))),
      pointsRepositoryProvider.overrideWith((ref) => SupabasePoints(db, ref.watch(cacheProvider))),
      absenceRepositoryProvider.overrideWith((ref) => SupabaseAbsence(db, ref.watch(cacheProvider))),
      notificationsRepositoryProvider.overrideWith((ref) => SupabaseNotifications(db, ref.watch(cacheProvider))),
      pointsSubmitterProvider.overrideWithValue(PaperSubmitter(db)),
      checkInRepositoryProvider.overrideWithValue(SupabaseCheckIn(db)),
      organizerRepositoryProvider.overrideWithValue(SupabaseOrganizer(db)),
      adminRepositoryProvider.overrideWithValue(SupabaseAdmin(db)),
      pushProvider.overrideWith((ref) {
        final local = LocalPush(ref.watch(notificationsRepositoryProvider));
        return Env.hasFcm ? FirebasePush(db, local) : local;
      }),
      mapsLauncherProvider.overrideWithValue(const PhoneMaps()),
      mapTilesProvider.overrideWithValue(() => TileLayer(urlTemplate: Env.tileUrl, userAgentPackageName: 'dev.campusevents.campus_events', maxZoom: 19)),
      keepAwakeProvider.overrideWithValue((on) => const MethodChannel('campus_events/screen').invokeMethod<void>('keepOn', on).ignore()),
      scannerProvider.overrideWithValue(scanner ?? (onCode) => _Camera(onCode)),
      positionProvider.overrideWithValue(() async {
        if (!await _locationAllowed()) return null;
        final p = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)));
        return (lat: p.latitude, lng: p.longitude);
      }),
      livePositionProvider.overrideWithValue(() async => await _locationAllowed()
          ? Geolocator.getPositionStream(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 5)).map((p) => LatLng(p.latitude, p.longitude))
          : null),
      attendancePdfProvider.overrideWithValue(buildAttendancePdf),
      fileOutputProvider.overrideWithValue(const _PhoneFiles()),
    ];

Future<bool> _locationAllowed() async {
  if (!await Geolocator.isLocationServiceEnabled()) return false;
  var p = await Geolocator.checkPermission();
  if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
  return p == LocationPermission.always || p == LocationPermission.whileInUse;
}

class _PhoneFiles implements FileOutput {
  const _PhoneFiles();
  @override
  Future<void> shareCsv(String name, String content) async {
    final bytes = Uint8List.fromList(utf8.encode(content));
    await SharePlus.instance.share(ShareParams(files: [XFile.fromData(bytes, mimeType: 'text/csv')], fileNameOverrides: [name]));
  }

  @override
  Future<void> printPdf(String name, Uint8List bytes) async {
    await Printing.layoutPdf(name: name, onLayout: (_) => bytes);
  }
}

class _Camera extends StatefulWidget {
  const _Camera(this.onCode);
  final void Function(String) onCode;
  @override
  State<_Camera> createState() => _CameraState();
}

class _CameraState extends State<_Camera> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MobileScanner(
        controller: _controller,
        onDetect: (c) {
          final v = c.barcodes.firstOrNull?.rawValue;
          if (v != null) widget.onCode(v);
        },
        errorBuilder: (context, error) => ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: EmptyState(
            icon: Icons.no_photography_outlined, title: context.l.cameraFailed,
            body: error.errorCode == MobileScannerErrorCode.permissionDenied ? context.l.cameraDenied : context.l.askOrganizer,
            action: error.errorCode == MobileScannerErrorCode.permissionDenied ? OutlinedButton(onPressed: Geolocator.openAppSettings, child: Text(context.l.openSettings)) : null,
          ),
        ),
      );
}
