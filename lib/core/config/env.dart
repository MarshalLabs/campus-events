/// Build settings, passed with --dart-define-from-file. No secrets belong here:
/// everything in the app can be read by anyone who has the APK.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'http://127.0.0.1:54321');
  static const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static const studentDomain = String.fromEnvironment('STUDENT_DOMAIN', defaultValue: 'students.asu.edu.jo');
  static const tileUrl = String.fromEnvironment('MAP_TILE_URL', defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');
  static const tileAttribution = String.fromEnvironment('MAP_ATTRIBUTION', defaultValue: '© OpenStreetMap');

  // Firebase. When empty, notifications use the local stand-in.
  static const fcmApiKey = String.fromEnvironment('FCM_API_KEY');
  static const fcmAppId = String.fromEnvironment('FCM_APP_ID');
  static const fcmSenderId = String.fromEnvironment('FCM_SENDER_ID');
  static const fcmProjectId = String.fromEnvironment('FCM_PROJECT_ID');
  static bool get hasFcm => fcmApiKey != '' && fcmAppId != '' && fcmSenderId != '' && fcmProjectId != '';
}
