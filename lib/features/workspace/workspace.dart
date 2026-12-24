import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../auth/domain/auth.dart';
import '../auth/presentation/providers.dart';
import '../events/presentation/providers.dart';

enum WorkspaceKind { student, club, admin }

/// One of the places a person works in. It only decides what is shown first;
/// the server decides what is allowed.
class Workspace {
  const Workspace(this.kind, [this.clubId]);
  static const student = Workspace(WorkspaceKind.student), admin = Workspace(WorkspaceKind.admin);
  final WorkspaceKind kind;
  final String? clubId;
  String get home => switch (kind) { WorkspaceKind.student => '/home', WorkspaceKind.club => '/club', WorkspaceKind.admin => '/admin' };
  String get key => clubId == null ? kind.name : 'club:$clubId';
  @override
  bool operator ==(Object other) => other is Workspace && other.key == key;
  @override
  int get hashCode => key.hashCode;
}

/// Everyone with a student number is a student. Leaders also get each club, and
/// admins get Admin. Staff without any role still see the student view, to read.
List<Workspace> workspacesFor(Profile p) {
  final list = [if (p.isStudent) Workspace.student, for (final c in p.clubs) Workspace(WorkspaceKind.club, c.clubId), if (p.isAdmin) Workspace.admin];
  return list.isEmpty ? const [Workspace.student] : list;
}

/// The last workspace used, or the first allowed one when that role is gone.
Workspace startWorkspace(Profile p, String? saved) {
  final all = workspacesFor(p);
  return all.where((w) => w.key == saved).firstOrNull ?? all.first;
}

class CurrentWorkspace extends Notifier<Workspace> {
  static const key = 'workspace';
  @override
  Workspace build() {
    final p = ref.watch(profileProvider).value;
    if (p == null) return Workspace.student;
    return startWorkspace(p, ref.read(prefsProvider).getString('$key:${p.id}'));
  }

  void open(Workspace w) {
    final p = ref.read(profileProvider).value;
    if (p == null || !workspacesFor(p).contains(w) || w == state) return;
    state = w;
    ref.read(prefsProvider).setString('$key:${p.id}', w.key).ignore();
  }
}

final workspaceProvider = NotifierProvider<CurrentWorkspace, Workspace>(CurrentWorkspace.new);

/// The workspace a link belongs to, or null when it can open where the person is.
Future<Workspace?> workspaceForLink(String route, Profile p, Ref ref) async {
  final all = workspacesFor(p), path = Uri.parse(route).pathSegments;
  if (route.startsWith('/admin')) return all.contains(Workspace.admin) ? Workspace.admin : null;
  if (route.startsWith('/organizer/event/')) {
    try {
      final club = (await ref.read(eventProvider(path[2]).future)).club.id;
      return all.where((w) => w.clubId == club).firstOrNull ?? (p.isAdmin ? Workspace.admin : null);
    } catch (_) {
      return null; // The screen itself explains what went wrong.
    }
  }
  if (route.startsWith('/event/') || route.startsWith('/external/')) return p.isStudent ? Workspace.student : null;
  return null;
}

/// Opens a notification or link: first the right workspace, then the screen.
final linkOpenerProvider = Provider<Future<void> Function(GoRouter router, String route)>((ref) => (router, route) async {
      const tabs = {'/home', '/map', '/my', '/inbox', '/club', '/admin'};
      final p = await ref.read(profileProvider.future);
      if (p == null) return;
      final target = await workspaceForLink(route, p, ref), now = ref.read(workspaceProvider);
      if (target != null && target != now) {
        ref.read(workspaceProvider.notifier).open(target);
        router.go(target.home);
      }
      if (route == '/inbox' && ref.read(workspaceProvider).kind != WorkspaceKind.student) return router.push('/notifications').ignore();
      tabs.contains(route) ? router.go(route) : router.push(route).ignore();
    });
