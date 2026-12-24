import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui.dart';
import 'providers.dart';

class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({super.key, required this.email});
  final String email;
  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  final _code = TextEditingController();
  Timer? _timer;
  int _wait = 60;
  String? _error;

  @override
  void initState() {
    super.initState();
    _countDown();
  }

  void _countDown() {
    _wait = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_wait <= 1) t.cancel();
      setState(() => _wait--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.trim().length != 6) return setState(() => _error = context.l.codeInvalid);
    // The router moves on by itself once the session starts.
    await ref.read(authRepositoryProvider).verifyCode(widget.email, _code.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return PlainPage(
      title: l.codeTitle,
      body: ListView(padding: const EdgeInsets.fromLTRB(Space.edge, Space.sm, Space.edge, Space.xl), children: [
        Text(l.codeSentTo(ltr(widget.email)), style: context.text.bodyLarge),
        const SizedBox(height: Space.xl),
        TextField(
          key: const Key('code'), controller: _code, autofocus: true, textDirection: TextDirection.ltr, textAlign: TextAlign.center, maxLength: 6,
          keyboardType: TextInputType.number, autofillHints: const [AutofillHints.oneTimeCode], style: context.text.headlineMedium!.copyWith(letterSpacing: 8),
          onChanged: (_) => setState(() => _error = null), decoration: InputDecoration(labelText: l.codeLabel, errorText: _error, counterText: ''),
        ),
        const SizedBox(height: Space.lg),
        BusyButton(label: l.signIn, onPressed: _verify),
        const SizedBox(height: Space.sm),
        BusyButton(
          label: _wait > 0 ? l.resendIn(_wait) : l.resendCode, outlined: true,
          onPressed: _wait > 0 ? null : () async {
            await ref.read(authRepositoryProvider).sendCode(widget.email);
            if (!context.mounted) return;
            context.say(l.codeSentAgain);
            _countDown();
          },
        ),
        const SizedBox(height: Space.lg),
        Text(l.codeHelp, style: context.text.bodySmall!.copyWith(color: context.colors.muted)),
      ]),
    );
  }
}
