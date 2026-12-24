import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ui.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_labels.dart';
import 'providers.dart';

/// First sign-in, and later "Edit details" from the profile.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.edit = false});
  final bool edit;
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final _start = widget.edit ? ref.read(profileProvider).value : null;
  late final _name = TextEditingController(text: _start?.fullName);
  late String? _faculty = _start?.facultyId;
  String? _nameError, _facultyError;
  late final _interests = {for (final t in EventType.values) if (_start?.interests.contains(t.name) ?? false) t};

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
    if (!widget.edit || !mounted) return;
    context.say(context.l.detailsSaved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, profile = ref.watch(profileProvider).value;
    return PlainPage(
      title: widget.edit ? l.editDetails : l.onboardingTitle, back: widget.edit,
      body: AsyncView(
        value: ref.watch(facultiesProvider), onRetry: () => ref.invalidate(facultiesProvider),
        builder: (faculties) => ListView(padding: const EdgeInsets.fromLTRB(Space.edge, Space.sm, Space.edge, Space.xl), children: [
          if (!widget.edit) SectionTitle(l.language),
          if (!widget.edit) Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [
            for (final (code, name) in const [('ar', 'العربية'), ('en', 'English')]) ChoiceChip(label: Text(name), selected: ref.watch(localeProvider) == code, onSelected: (_) => ref.read(localeProvider.notifier).set(code)),
          ]),
          if (profile?.studentNumber != null) ...[
            const SizedBox(height: Space.lg),
            InfoLine(icon: Icons.badge_outlined, text: '${l.studentNumber}: ${ltr(profile!.studentNumber!)}', sub: l.numberFromEmail),
          ],
          const SizedBox(height: Space.lg),
          TextField(key: const Key('name'), controller: _name, textCapitalization: TextCapitalization.words, maxLength: 120, decoration: InputDecoration(labelText: l.fullName, helperText: l.fullNameHelp, errorText: _nameError, counterText: '')),
          const SizedBox(height: Space.lg),
          DropdownButtonFormField<String>(
            key: const Key('faculty'), isExpanded: true, itemHeight: null, isDense: !context.largeText, selectedItemBuilder: (context) => chosenTexts(context, faculties.map((f) => f.name(context.lang))), style: context.text.bodyLarge, initialValue: _faculty, decoration: InputDecoration(labelText: l.faculty, errorText: _facultyError),
            items: [for (final f in faculties) DropdownMenuItem(value: f.id, child: Padding(padding: const EdgeInsets.symmetric(vertical: Space.sm), child: Text(f.name(context.lang))))],
            onChanged: (v) => setState(() => _faculty = v),
          ),
          SectionTitle(l.interests),
          Text(l.interestsHelp, style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
          const SizedBox(height: Space.sm),
          Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [
            for (final t in EventType.values) FilterChip(label: Text(eventTypeLabel(l, t)), selected: _interests.contains(t), onSelected: (v) => setState(() => v ? _interests.add(t) : _interests.remove(t)))
          ]),
        ]),
      ),
      bottomNavigationBar: BottomAction(child: BusyButton(label: widget.edit ? l.saveChanges : l.start, onPressed: () => _save(profile?.isStudent ?? true))),
    );
  }
}
