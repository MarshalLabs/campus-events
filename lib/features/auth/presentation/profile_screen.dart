import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../events/presentation/providers.dart';
import '../../notifications/presentation/providers.dart';
import '../../points/domain/points.dart';
import '../../points/presentation/providers.dart';
import '../domain/auth.dart';
import 'providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    if (!await confirm(context, title: l.deleteAccountTitle, body: l.deleteAccountBody, yes: l.deleteAccount, danger: true)) return;
    try {
      final auth = ref.read(authRepositoryProvider);
      await stopPush(ref);
      await auth.deleteAccount();
    } catch (e) {
      if (context.mounted) context.sayError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, unread = ref.watch(unreadInboxProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabProfile)),
      body: AsyncView<Profile?>(
        value: ref.watch(profileProvider), onRetry: () => ref.invalidate(profileProvider),
        builder: (p) {
          if (p == null) return const LoadingState();
          final faculty = (ref.watch(facultiesProvider).value ?? const <Faculty>[]).where((f) => f.id == p.facultyId).firstOrNull;
          final clubs = ref.watch(clubsProvider).value ?? const [];
          Widget row(IconData i, String t, VoidCallback f, {Widget? trailing, Color? color}) => ListTile(
              leading: Icon(i, color: color), title: Text(t, style: color == null ? null : context.text.bodyLarge!.copyWith(color: color)), trailing: trailing ?? (color == null ? const Icon(Icons.chevron_right_rounded) : null), onTap: f);
          return RefreshList(
            onRefresh: () async {
              ref.invalidate(profileProvider);
              ref.invalidate(activitiesProvider);
              await ref.read(profileProvider.future);
            },
            children: [
              Text(p.fullName ?? '', style: context.text.headlineSmall),
              if (p.studentNumber != null) Text(ltr(p.studentNumber!), style: context.text.bodyLarge),
              if (faculty != null) Text(faculty.name(context.lang), style: context.text.bodyMedium!.copyWith(color: context.colors.muted)),
              if (p.isStudent) ...[const SizedBox(height: Space.lg), _PointsPanel(value: ref.watch(activitiesProvider))],
              if (p.isOrganizer) ...[
                SectionTitle(l.clubTools),
                Panel(padding: EdgeInsets.zero, child: Column(children: [
                  for (final r in p.clubs)
                    row(Icons.groups_outlined, clubs.where((c) => c.id == r.clubId).firstOrNull?.name(context.lang) ?? l.club, () => context.push('/organizer/club/${r.clubId}'))
                ])),
              ],
              if (p.isAdmin) ...[
                SectionTitle(l.adminTools),
                Panel(padding: EdgeInsets.zero, child: Column(children: [
                  row(Icons.fact_check_outlined, l.approvals, () => context.push('/admin')),
                  row(Icons.groups_outlined, l.clubs, () => context.push('/admin/clubs')),
                  if (p.isSuperAdmin) row(Icons.admin_panel_settings_outlined, l.facultiesAndAdmins, () => context.push('/admin/people')),
                ])),
              ],
              SectionTitle(l.settings),
              Panel(padding: EdgeInsets.zero, child: Column(children: [
                row(Icons.edit_outlined, l.editDetails, () => context.push('/edit-details')),
                row(Icons.inbox_outlined, l.inbox, () => context.push('/inbox'), trailing: unread > 0 ? Badge(label: Text('$unread', semanticsLabel: l.unreadCount(unread))) : null),
                row(Icons.notifications_outlined, l.notificationSettings, () => context.push('/notification-settings')),
                row(Icons.translate_rounded, context.lang == 'ar' ? 'English' : 'العربية', () async {
                  final next = context.lang == 'ar' ? 'en' : 'ar';
                  await ref.read(localeProvider.notifier).set(next);
                  // Server messages use this language too. If it fails, the app itself still switches.
                  await ref.read(authRepositoryProvider).saveProfile(locale: next).catchError((_) {});
                }),
                row(Icons.privacy_tip_outlined, l.privacyPolicy, () => context.push('/privacy')),
                row(Icons.info_outline_rounded, l.about, () => context.push('/about')),
              ])),
              const SizedBox(height: Space.lg),
              Panel(padding: EdgeInsets.zero, child: Column(children: [
                row(Icons.logout_rounded, l.signOut, () async {
                  if (!await confirm(context, title: l.signOutTitle, yes: l.signOut)) return;
                  final auth = ref.read(authRepositoryProvider);
                  await stopPush(ref);
                  await auth.signOut();
                }, trailing: const SizedBox.shrink()),
                row(Icons.delete_outline_rounded, l.deleteAccount, () => _delete(context, ref), color: context.colors.danger),
              ])),
            ],
          );
        },
      ),
    );
  }
}

class _PointsPanel extends StatelessWidget {
  const _PointsPanel({required this.value});
  final AsyncValue<List<Activity>> value;
  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.colors, list = value.value;
    final left = list?.where((a) => a.submission == SubmissionStatus.notSubmitted).length ?? 0;
    return Material(
      color: c.header, borderRadius: Corner.medium, clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/activities'),
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.recordedInApp, style: context.text.labelMedium!.copyWith(color: c.onHeaderMuted)),
              Text(list == null ? (value.hasError ? l.notAvailable : '…') : l.pointsCount(totalPoints(list)), style: context.text.headlineMedium!.copyWith(color: c.onHeader)),
              if (left > 0) Text(l.notSubmittedCount(left), style: context.text.bodySmall!.copyWith(color: c.onHeaderMuted)),
            ])),
            Text(l.myActivities, style: context.text.labelLarge!.copyWith(color: c.onHeader)),
            Icon(Icons.chevron_right_rounded, color: c.onHeader),
          ]),
        ),
      ),
    );
  }
}
