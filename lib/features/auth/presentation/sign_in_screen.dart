import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/art/art.dart';
import '../../../core/config/brand.dart';
import '../../../core/config/env.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';
import '../domain/auth.dart';
import 'providers.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _input = TextEditingController();
  bool _staff = false;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _staff ? (looksLikeEmail(_input.text) ? _input.text.trim() : null) : studentEmail(_input.text, Env.studentDomain);
    setState(() => _error = email == null ? (_staff ? context.l.emailInvalid : context.l.studentNumberInvalid) : null);
    if (email == null) return;
    await ref.read(authRepositoryProvider).sendCode(email);
    if (mounted) await context.push('/code', extra: email);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.colors;
    final lang = ref.watch(localeProvider);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          OnDark(child: ColoredBox(
            color: AppColors.night,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: Padding(
                      padding: const EdgeInsets.only(top: Space.md),
                      child: MergeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const BrandMark(color: AppColors.onNight),
                        if (!Brand.approvedByUniversity) Text(l.pilotNote, style: context.text.bodySmall!.copyWith(color: AppColors.onNightMuted)),
                      ])),
                    )),
                    TextButton(style: TextButton.styleFrom(foregroundColor: AppColors.onNight), onPressed: () => ref.read(localeProvider.notifier).set(lang == 'ar' ? 'en' : 'ar'), child: Text(lang == 'ar' ? 'English' : 'العربية')),
                  ]),
                  // The gate, in place of a logo, until the university sends its own.
                  // It makes room while typing, so the keyboard never covers the button.
                  if (!context.largeText)
                    AnimatedSize(
                      duration: context.still ? Duration.zero : Motion.normal,
                      child: MediaQuery.viewInsetsOf(context).bottom > 0 ? const SizedBox(height: Space.lg) : const Padding(padding: EdgeInsets.only(top: Space.xl), child: Center(child: PlaceArt(PlaceKind.gate, width: 180, height: 200, foot: 0))),
                    ),
                ]),
              ),
            ),
          )),
          Padding(
            padding: const EdgeInsets.all(Space.xl),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Semantics(header: true, headingLevel: 1, container: true, child: Text(l.signInTitle, style: context.text.headlineSmall)),
              const SizedBox(height: Space.xs),
              Text(l.signInBody, style: context.text.bodyLarge!.copyWith(color: c.muted)),
              const SizedBox(height: Space.xl),
              TextField(
                key: const Key('login'), controller: _input, textDirection: TextDirection.ltr, autocorrect: false,
                keyboardType: _staff ? TextInputType.emailAddress : TextInputType.number, textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() => _error = null), onSubmitted: (_) => _send().catchError((Object e) => context.mounted ? context.sayError(e) : null),
                decoration: InputDecoration(labelText: _staff ? l.staffEmail : l.studentNumber, errorText: _error),
              ),
              if (!_staff)
                Padding(
                  padding: const EdgeInsets.only(top: Space.sm),
                  child: Text(l.codeGoesTo(ltr('${_input.text.trim().isEmpty ? '…' : normalizeDigits(_input.text.trim())}@${Env.studentDomain}')), style: context.text.bodySmall!.copyWith(color: c.muted)),
                ),
              const SizedBox(height: Space.xl),
              BusyButton(label: l.sendCode, onPressed: _send),
              TextButton(
                  onPressed: () => setState(() {
                        _staff = !_staff;
                        _error = null;
                        _input.clear();
                      }),
                  child: Text(_staff ? l.studentSignIn : l.staffSignIn)),
              TextButton(onPressed: () => context.push('/privacy'), child: Text(l.privacyPolicy)),
            ]),
          ),
        ]),
      ),
    );
  }
}
