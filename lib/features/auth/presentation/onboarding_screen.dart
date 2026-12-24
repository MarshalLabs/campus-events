import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_labels.dart';
import 'providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _name = TextEditingController();
  String? _faculty, _nameError, _facultyError;
  final _interests = <EventType>{};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(bool isStudent) async {
    setState(() {
      _nameError = _name.text.trim().length < 2 ? context.l.nameRequired : null;
      _facultyError = isStudent && _faculty == null ? context.l.facultyRequired : null;
    });
    if (_nameError != null || _facultyError != null) return;
    await ref.read(authRepositoryProvider).saveProfile(fullName: _name.text, facultyId: _faculty, locale: ref.read(localeProvider), interests: [for (final i in _interests) i.name]);
    ref.invalidate(profileProvider);
    await ref.read(profileProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, profile = ref.watch(profileProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.onboardingTitle), automaticallyImplyLeading: false),
      body: AsyncView(
        value: ref.watch(facultiesProvider), onRetry: () => ref.invalidate(facultiesProvider),
        builder: (faculties) => ListView(padding: const EdgeInsets.all(Space.xl), children: [
          SectionTitle(l.language),
          SegmentedButton<String>(segments: const [ButtonSegment(value: 'ar', label: Text('العربية')), ButtonSegment(value: 'en', label: Text('English'))],
              selected: {ref.watch(localeProvider)}, onSelectionChanged: (s) => ref.read(localeProvider.notifier).set(s.first)),
          if (profile?.studentNumber != null) ...[
            const SizedBox(height: Space.lg),
            InfoLine(icon: Icons.badge_outlined, text: '${l.studentNumber}: ${ltr(profile!.studentNumber!)}', sub: l.numberFromEmail),
          ],
          const SizedBox(height: Space.lg),
          TextField(key: const Key('name'), controller: _name, textCapitalization: TextCapitalization.words, maxLength: 120, decoration: InputDecoration(labelText: l.fullName, helperText: l.fullNameHelp, errorText: _nameError, counterText: '')),
          const SizedBox(height: Space.lg),
          DropdownButtonFormField<String>(
            key: const Key('faculty'), isExpanded: true, initialValue: _faculty, decoration: InputDecoration(labelText: l.faculty, errorText: _facultyError),
            items: [for (final f in faculties) DropdownMenuItem(value: f.id, child: Text(f.name(context.lang), overflow: TextOverflow.ellipsis))],
            onChanged: (v) => setState(() => _faculty = v),
          ),
          SectionTitle(l.interests),
          Text(l.interestsHelp, style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
          const SizedBox(height: Space.sm),
          Wrap(spacing: Space.sm, children: [
            for (final t in EventType.values) FilterChip(label: Text(eventTypeLabel(l, t)), selected: _interests.contains(t), onSelected: (v) => setState(() => v ? _interests.add(t) : _interests.remove(t)))
          ]),
        ]),
      ),
      bottomNavigationBar: BottomAction(child: BusyButton(label: l.start, onPressed: () => _save(profile?.isStudent ?? true))),
    );
  }
}
