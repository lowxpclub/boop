import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/backend/backend_config.dart';
import '../../../core/router/routes.dart';
import '../../../core/shell/hud_page.dart';
import '../../../theme/lowxp_palette.dart';
import '../../../theme/lowxp_typography.dart';
import '../../../widgets/lowxp/lowxp.dart';
import '../data/auth_repository.dart';
import '../domain/auth_session.dart';

enum _Action { sendCode, verifyCode, google, guest }

/// Email code, Google, or browse as a guest. Returns to the Guide tab once a
/// session starts.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  String? _codeSentTo;
  _Action? _busy;

  /// Shown inside the card whose action failed, so it is next to the
  /// button the person just pressed.
  ({_Action source, String message})? _error;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _codePattern = RegExp(r'^\d{6,10}$');

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(BoopRoutes.guide);
    }
  }

  Future<void> _run(_Action action, Future<void> Function() body) async {
    if (_busy != null) return;
    setState(() {
      _busy = action;
      _error = null;
    });
    try {
      await body();
    } on AuthFailure catch (e) {
      if (mounted) {
        setState(() => _error = (source: action, message: e.message));
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _sendCode() {
    final email = _email.text.trim();
    if (!_emailPattern.hasMatch(email)) {
      setState(
        () => _error = (
          source: _Action.sendCode,
          message: 'Enter a valid email address.',
        ),
      );
      return Future.value();
    }
    return _run(_Action.sendCode, () async {
      await ref.read(authRepositoryProvider).sendEmailCode(email);
      if (mounted) setState(() => _codeSentTo = email);
    });
  }

  Future<void> _verifyCode() {
    final email = _codeSentTo;
    final code = _code.text.trim();
    if (email == null) return Future.value();
    if (!_codePattern.hasMatch(code)) {
      setState(
        () => _error = (
          source: _Action.verifyCode,
          message: 'Enter the number code from the email.',
        ),
      );
      return Future.value();
    }
    return _run(
      _Action.verifyCode,
      () => ref
          .read(authRepositoryProvider)
          .verifyEmailCode(email: email, code: code),
    );
  }

  List<Widget> _errorFor(Set<_Action> sources) => [
    if (_error case (
      :final source,
      :final message,
    ) when sources.contains(source)) ...[
      const SizedBox(height: 14),
      _ErrorNote(message),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    ref.listen(authSessionProvider, (previous, next) {
      final before = previous?.value?.status;
      final now = next.value?.status;
      if (now != before &&
          (now == AuthStatus.member || now == AuthStatus.guest)) {
        LowxpHaptics.ready();
        context.go(BoopRoutes.guide);
      }
    });

    final p = LowxpPalette.of(context);
    final problems = ref.watch(backendProblemsProvider);
    final session = ref.watch(authSessionProvider).value;
    final ready = problems.isEmpty;
    final idle = ready && _busy == null;

    return Scaffold(
      backgroundColor: p.canvas,
      body: HudPage(
        eyebrow: 'Account',
        title: 'join the pack',
        kana: 'なかま',
        intro: session?.status == AuthStatus.guest
            ? 'You are browsing as a guest. Sign in to keep your boops.'
            : 'Sign in to log boops and earn XP, or look around as a guest.',
        onBack: _leave,
        children: [
          if (!ready) ...[
            _BackendMissingCard(problems: problems),
            const SizedBox(height: 16),
          ],
          HudCard(
            title: 'Email code',
            status: _codeSentTo == null ? null : 'Code sent',
            statusColor: p.safe,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _codeSentTo == null
                      ? 'We email you a one-time code. On this device you can '
                            'also tap the link in that email.'
                      : 'Check $_codeSentTo for the code.',
                  style: LowxpType.body.copyWith(color: p.muted, fontSize: 12),
                ),
                const SizedBox(height: 14),
                _HudField(
                  controller: _email,
                  label: 'Email',
                  hint: 'you@example.com',
                  enabled: ready && _codeSentTo == null,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  onSubmitted: (_) => _sendCode(),
                ),
                if (_codeSentTo != null) ...[
                  const SizedBox(height: 12),
                  _HudField(
                    controller: _code,
                    label: 'Code',
                    hint: '123456',
                    enabled: ready,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    onSubmitted: (_) => _verifyCode(),
                  ),
                ],
                const SizedBox(height: 16),
                OffsetTactileButton(
                  label: _codeSentTo == null
                      ? (_busy == _Action.sendCode ? 'SENDING…' : 'SEND CODE')
                      : (_busy == _Action.verifyCode
                            ? 'CHECKING…'
                            : 'VERIFY CODE'),
                  variant: OffsetTactileVariant.rose,
                  expand: true,
                  onPressed: idle
                      ? (_codeSentTo == null ? _sendCode : _verifyCode)
                      : null,
                ),
                ..._errorFor({_Action.sendCode, _Action.verifyCode}),
                if (_codeSentTo != null) ...[
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: _busy == null
                        ? () => setState(() {
                            _codeSentTo = null;
                            _code.clear();
                            _error = null;
                          })
                        : null,
                    child: Text(
                      'USE A DIFFERENT EMAIL',
                      style: LowxpType.hud.copyWith(color: p.accentText),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          HudCard(
            title: 'Google',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Opens Google in your browser, then brings you back here.',
                  style: LowxpType.body.copyWith(color: p.muted, fontSize: 12),
                ),
                const SizedBox(height: 14),
                OffsetTactileButton(
                  label: _busy == _Action.google
                      ? 'OPENING…'
                      : 'CONTINUE WITH GOOGLE',
                  expand: true,
                  onPressed: idle
                      ? () => _run(
                          _Action.google,
                          ref.read(authRepositoryProvider).signInWithGoogle,
                        )
                      : null,
                ),
                ..._errorFor({_Action.google}),
              ],
            ),
          ),
          if (session?.status != AuthStatus.guest) ...[
            const SizedBox(height: 16),
            HudCard(
              title: 'Just looking',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Guests can browse, with locations shown to about 200 m. '
                    'Logging boops, feedings and SOS needs an account.',
                    style: LowxpType.body.copyWith(
                      color: p.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 14),
                  OffsetTactileButton(
                    label: _busy == _Action.guest
                        ? 'STARTING…'
                        : 'BROWSE AS GUEST',
                    variant: OffsetTactileVariant.ghost,
                    expand: true,
                    onPressed: idle
                        ? () => _run(
                            _Action.guest,
                            ref.read(authRepositoryProvider).continueAsGuest,
                          )
                        : null,
                  ),
                  ..._errorFor({_Action.guest}),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shown when this build cannot reach a backend, with the exact fix.
class _BackendMissingCard extends StatelessWidget {
  const _BackendMissingCard({required this.problems});

  final List<String> problems;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    final body = LowxpType.body.copyWith(color: p.text, fontSize: 12);
    return HudCard(
      title: 'Backend not configured',
      status: 'Offline',
      statusColor: p.caution,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final problem in problems) ...[
            Text(problem, style: body),
            const SizedBox(height: 6),
          ],
          const SizedBox(height: 6),
          Text(
            'Copy env/supabase.example.json to env/supabase.json, add your '
            'project URL and publishable key, then run:',
            style: body.copyWith(color: p.muted),
          ),
          const SizedBox(height: 10),
          DecoratedBox(
            decoration: BoxDecoration(
              color: p.well,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: p.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SelectableText(
                BackendConfig.runCommand,
                style: LowxpType.hud.copyWith(
                  color: p.highlight,
                  letterSpacing: .2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorNote extends StatelessWidget {
  const _ErrorNote(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.sos.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.sos),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline_rounded, size: 16, color: p.sos),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: LowxpType.body.copyWith(color: p.text, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mono label over a flat well with a 1 px border; rose when focused.
class _HudField extends StatelessWidget {
  const _HudField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.enabled,
    required this.keyboardType,
    required this.autofillHints,
    required this.onSubmitted,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final bool enabled;
  final TextInputType keyboardType;
  final List<String> autofillHints;
  final ValueChanged<String> onSubmitted;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: inputFormatters,
      textInputAction: TextInputAction.done,
      onSubmitted: onSubmitted,
      style: LowxpType.body.copyWith(color: p.highlight, fontSize: 14),
      decoration: InputDecoration(
        labelText: label.toUpperCase(),
        labelStyle: LowxpType.hud.copyWith(color: p.muted),
        floatingLabelStyle: LowxpType.hud.copyWith(color: p.accentText),
        hintText: hint,
        hintStyle: LowxpType.body.copyWith(
          color: p.muted.withValues(alpha: .6),
          fontSize: 14,
        ),
        filled: true,
        fillColor: p.well,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: border(p.line),
        enabledBorder: border(p.line),
        disabledBorder: border(p.line.withValues(alpha: .5)),
        focusedBorder: border(p.accent, 1.5),
      ),
    );
  }
}
