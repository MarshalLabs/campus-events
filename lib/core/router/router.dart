import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers.dart';
import '../../features/absence/presentation/absence_screen.dart';
import '../../features/admin/presentation/admin_events_screen.dart';
import '../../features/admin/presentation/admin_screen.dart';
import '../../features/admin/presentation/clubs_admin_screen.dart';
import '../../features/admin/presentation/people_admin_screen.dart';
import '../../features/admin/presentation/review_screen.dart';
import '../../features/auth/presentation/about_screen.dart';
import '../../features/auth/presentation/code_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/providers.dart';
import '../../features/auth/presentation/settings_screen.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/campus_map/domain/route.dart';
import '../../features/campus_map/presentation/directions_screen.dart';
import '../../features/campus_map/presentation/map_screen.dart';
import '../../features/campus_map/presentation/walk_screen.dart';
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
import '../../features/organizer/presentation/club_events_screen.dart';
import '../../features/organizer/presentation/club_screen.dart';
import '../../features/organizer/presentation/club_today_screen.dart';
import '../../features/organizer/presentation/event_form_screen.dart';
import '../../features/organizer/presentation/manage_event_screen.dart';
import '../../features/organizer/presentation/roster_screen.dart';
import '../../features/points/presentation/activity_screen.dart';
import '../../features/registration/presentation/my_events_screen.dart';
import '../../features/workspace/workspace.dart';
import 'shell.dart';

const _open = {'/signin', '/code', '/about', '/privacy'};

/// Where a person must be, given who they are. Null means "stay".
String? redirectFor({required String path, required AsyncValue<String?> user, required AsyncValue<bool?> complete, String home = '/home'}) {
  if (!user.hasValue) return path == '/splash' ? null : '/splash';
  if (user.value == null) return _open.contains(path) ? null : '/signin';
  if (!complete.hasValue || complete.value == null) return path == '/splash' ? null : '/splash';
  if (!complete.value!) return path == '/onboarding' || path == '/privacy' ? null : '/onboarding';
  return path == '/splash' || path == '/signin' || path == '/code' || path == '/onboarding' ? home : null;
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
    redirect: (_, s) {
      final path = s.uri.path, p = ref.read(profileProvider).value;
      // From the profile itself: workspaceProvider may not have heard about a new profile yet.
      final home = p == null ? '/home' : startWorkspace(p, ref.read(prefsProvider).getString('${CurrentWorkspace.key}:${p.id}')).home;
      final where = redirectFor(path: path, user: ref.read(userIdProvider), complete: ref.read(profileProvider).whenData((p) => p?.isComplete), home: home);
      if (where != null || p == null) return where;
      // Only a shortcut for people without the role. The server refuses the data anyway.
      if (path.startsWith('/admin') && !p.isAdmin || path == '/admin/people' && !p.isSuperAdmin || (path == '/club' || path.startsWith('/club/')) && !p.isOrganizer) return home;
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/signin', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/code', builder: (_, s) => CodeScreen(email: s.extra as String? ?? '')),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
      GoRoute(path: '/edit-details', builder: (_, _) => const OnboardingScreen(edit: true)),
      GoRoute(path: '/privacy', builder: (_, _) => const PrivacyScreen()),
      _workspace(WorkspaceKind.student, {'/home': const HomeScreen(), '/map': const MapScreen(), '/my': const MyEventsScreen(), '/inbox': const InboxScreen()}),
      _workspace(WorkspaceKind.club, {'/club': const ClubTodayScreen(), '/club/events': const ClubEventsScreen(), '/club/about': const ClubScreen()}),
      _workspace(WorkspaceKind.admin, {'/admin': const AdminScreen(), '/admin/events': const AdminEventsScreen(), '/admin/clubs': const ClubsAdminScreen(), '/admin/people': const PeopleAdminScreen()}),
      GoRoute(path: '/admin/event/:id', builder: (_, s) => ReviewEventScreen(key: ValueKey(id(s)), id: id(s))),
      GoRoute(path: '/admin/external/:id', builder: (_, s) => ReviewExternalScreen(key: ValueKey(id(s)), id: id(s))),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      // Old addresses that may still be saved somewhere.
      GoRoute(path: '/profile', redirect: (_, _) => '/settings'),
      GoRoute(path: '/activities', redirect: (_, _) => '/my?show=attended'),
      // The Club and Admin workspaces have no Inbox tab, so it opens as a page there.
      GoRoute(path: '/notifications', builder: (_, _) => const InboxScreen(page: true)),
      GoRoute(path: '/activity/:id', builder: (_, s) => ActivityScreen(id: id(s))),
      GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
      GoRoute(path: '/scan', builder: (_, _) => const ScanScreen()),
      GoRoute(path: '/notification-settings', builder: (_, _) => const NotificationSettingsScreen()),
      GoRoute(path: '/event/:id', builder: (_, s) => EventScreen(id: id(s)), routes: [
        GoRoute(path: 'channel', builder: (_, s) => ChannelScreen(eventId: id(s))),
        GoRoute(path: 'absence', builder: (_, s) => AbsenceScreen(eventId: id(s))),
        GoRoute(path: 'map', builder: (_, s) => MapScreen(eventId: id(s))),
        GoRoute(path: 'directions', builder: (_, s) => DirectionsScreen(eventId: id(s)), routes: [GoRoute(path: 'walk', builder: (_, s) => _walk(s, eventId: id(s)))]),
      ]),
      GoRoute(path: '/place/:id/directions', builder: (_, s) => DirectionsScreen(placeId: id(s)), routes: [GoRoute(path: 'walk', builder: (_, s) => _walk(s, placeId: id(s)))]),
      GoRoute(path: '/external/:id', builder: (_, s) => ExternalScreen(id: id(s))),
      GoRoute(path: '/external-form', builder: (_, s) => ExternalFormScreen(clubId: s.uri.queryParameters['club'], id: s.uri.queryParameters['id'])),
      GoRoute(path: '/organizer/club/:id', builder: (_, s) => ClubEventsScreen(clubId: id(s))),
      GoRoute(path: '/organizer/new', builder: (_, s) => EventFormScreen(clubId: s.uri.queryParameters['club']!)),
      GoRoute(path: '/organizer/event/:id', builder: (_, s) => ManageEventScreen(id: id(s)), routes: [
        GoRoute(path: 'edit', builder: (_, s) => EventFormScreen(eventId: id(s))),
        GoRoute(path: 'check-in', builder: (_, s) => LiveCheckInScreen(eventId: id(s))),
        GoRoute(path: 'roster', builder: (_, s) => RosterScreen(eventId: id(s))),
      ]),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellRoute _workspace(WorkspaceKind kind, Map<String, Widget> tabs) => StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(shell: shell, kind: kind),
      branches: [
        for (final MapEntry(key: path, value: screen) in tabs.entries)
          StatefulShellBranch(routes: [GoRoute(path: path, builder: (_, s) => path == '/my' ? MyEventsScreen(key: ValueKey(s.uri.query), attended: s.uri.queryParameters['show'] == 'attended') : screen)]),
      ],
    );

WalkScreen _walk(GoRouterState s, {String? eventId, String? placeId}) {
  final q = s.uri.queryParameters;
  return WalkScreen(eventId: eventId, placeId: placeId, start: StartPoint.values.asNameMap()[q['from']] ?? StartPoint.gate, stepFree: q['stepFree'] == '1');
}
