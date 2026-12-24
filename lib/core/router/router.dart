import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/absence/presentation/absence_screen.dart';
import '../../features/admin/presentation/admin_screen.dart';
import '../../features/admin/presentation/clubs_admin_screen.dart';
import '../../features/admin/presentation/people_admin_screen.dart';
import '../../features/admin/presentation/review_screen.dart';
import '../../features/auth/presentation/about_screen.dart';
import '../../features/auth/presentation/code_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/auth/presentation/providers.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/campus_map/presentation/map_screen.dart';
import '../../features/channels/presentation/channel_screen.dart';
import '../../features/check_in/presentation/live_check_in_screen.dart';
import '../../features/check_in/presentation/scan_screen.dart';
import '../../features/events/presentation/event_screen.dart';
import '../../features/events/presentation/home_screen.dart';
import '../../features/events/presentation/search_screen.dart';
import '../../features/external_events/presentation/external_form_screen.dart';
import '../../features/external_events/presentation/external_screen.dart';
import '../../features/notifications/presentation/inbox_screen.dart';
import '../../features/notifications/presentation/notification_settings_screen.dart';
import '../../features/organizer/presentation/club_screen.dart';
import '../../features/organizer/presentation/event_form_screen.dart';
import '../../features/organizer/presentation/manage_event_screen.dart';
import '../../features/organizer/presentation/roster_screen.dart';
import '../../features/points/presentation/activities_screen.dart';
import '../../features/registration/presentation/my_events_screen.dart';
import 'shell.dart';

const _open = {'/signin', '/code', '/about', '/privacy'};

/// Where a person must be, given who they are. Null means "stay".
String? redirectFor({required String path, required AsyncValue<String?> user, required AsyncValue<bool?> complete}) {
  if (!user.hasValue) return path == '/splash' ? null : '/splash';
  if (user.value == null) return _open.contains(path) ? null : '/signin';
  if (!complete.hasValue || complete.value == null) return path == '/splash' ? null : '/splash';
  if (!complete.value!) return path == '/onboarding' || path == '/privacy' ? null : '/onboarding';
  return path == '/splash' || path == '/signin' || path == '/code' || path == '/onboarding' ? '/home' : null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final changed = ValueNotifier(0);
  ref.onDispose(changed.dispose);
  ref.listen(userIdProvider, (_, _) => changed.value++);
  ref.listen(profileProvider, (_, _) => changed.value++);
  String id(GoRouterState s) => s.pathParameters['id']!;
  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: changed,
    redirect: (_, s) => redirectFor(path: s.uri.path, user: ref.read(userIdProvider), complete: ref.read(profileProvider).whenData((p) => p?.isComplete)),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/signin', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/code', builder: (_, s) => CodeScreen(email: s.extra as String? ?? '')),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
      GoRoute(path: '/edit-details', builder: (_, _) => const OnboardingScreen(edit: true)),
      GoRoute(path: '/privacy', builder: (_, _) => const PrivacyScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/map', builder: (_, _) => const MapScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/my', builder: (_, _) => const MyEventsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())]),
        ],
      ),
      GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
      GoRoute(path: '/scan', builder: (_, _) => const ScanScreen()),
      GoRoute(path: '/activities', builder: (_, _) => const ActivitiesScreen()),
      GoRoute(path: '/inbox', builder: (_, _) => const InboxScreen()),
      GoRoute(path: '/notification-settings', builder: (_, _) => const NotificationSettingsScreen()),
      GoRoute(path: '/event/:id', builder: (_, s) => EventScreen(id: id(s)), routes: [
        GoRoute(path: 'channel', builder: (_, s) => ChannelScreen(eventId: id(s))),
        GoRoute(path: 'absence', builder: (_, s) => AbsenceScreen(eventId: id(s))),
        GoRoute(path: 'map', builder: (_, s) => MapScreen(eventId: id(s))),
      ]),
      GoRoute(path: '/external/:id', builder: (_, s) => ExternalScreen(id: id(s))),
      GoRoute(path: '/external-form', builder: (_, s) => ExternalFormScreen(clubId: s.uri.queryParameters['club'], id: s.uri.queryParameters['id'])),
      GoRoute(path: '/organizer/club/:id', builder: (_, s) => ClubScreen(clubId: id(s))),
      GoRoute(path: '/organizer/new', builder: (_, s) => EventFormScreen(clubId: s.uri.queryParameters['club']!)),
      GoRoute(path: '/organizer/event/:id', builder: (_, s) => ManageEventScreen(id: id(s)), routes: [
        GoRoute(path: 'edit', builder: (_, s) => EventFormScreen(eventId: id(s))),
        GoRoute(path: 'check-in', builder: (_, s) => LiveCheckInScreen(eventId: id(s))),
        GoRoute(path: 'roster', builder: (_, s) => RosterScreen(eventId: id(s))),
      ]),
      GoRoute(path: '/admin', builder: (_, _) => const AdminScreen(), routes: [
        GoRoute(path: 'event/:id', builder: (_, s) => ReviewEventScreen(id: id(s))),
        GoRoute(path: 'external/:id', builder: (_, s) => ReviewExternalScreen(id: id(s))),
        GoRoute(path: 'clubs', builder: (_, _) => const ClubsAdminScreen()),
        GoRoute(path: 'people', builder: (_, _) => const PeopleAdminScreen()),
      ]),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
