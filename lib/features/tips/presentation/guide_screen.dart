import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/shell/hud_page.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/auth_session.dart';
import '../../../theme/lowxp_mode.dart';
import '../../../theme/lowxp_palette.dart';
import '../../../theme/lowxp_typography.dart';
import '../../../widgets/lowxp/lowxp.dart';

/// Guide & Profile tab: caretaker account card, studio theme switch and the
/// field guide outline. Guides arrive in a later phase.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return HudPage(
      eyebrow: 'CARETAKER',
      title: 'you & the pack',
      kana: 'ともだち',
      children: [
        const _CaretakerCard(),
        const SizedBox(height: 16),
        const _ThemeCard(),
        const SizedBox(height: 16),
        HudCard(
          title: "Do's & don'ts field guide",
          child: Column(
            children: [
              for (final (i, topic) in const [
                'Approaching a stray',
                'Feeding without fuss',
                'When to call SOS',
              ].indexed) ...[
                if (i > 0) const DashedDivider(),
                _TopicRow(topic),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Column(
            children: [
              StudioSignature(color: p.muted),
              const SizedBox(height: 4),
              Text(
                'v0.1.0 · PHASE 2 ACCOUNTS',
                style: LowxpType.hud.copyWith(color: p.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Who you are to the pack: guest, member (verified or not), or a build
/// without a backend. XP is read from the profile; nothing here is invented.
class _CaretakerCard extends ConsumerWidget {
  const _CaretakerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = LowxpPalette.of(context);
    final session =
        ref.watch(authSessionProvider).value ??
        ref.read(authRepositoryProvider).current;
    final profile = ref.watch(caretakerProfileProvider);
    final member = session.status == AuthStatus.member;
    final verified = profile.value?.isVerified ?? false;

    final (name, status, statusColor, note) = switch (session.status) {
      AuthStatus.unavailable => (
        'guest',
        'Offline',
        p.caution,
        'Accounts are not set up in this build.',
      ),
      AuthStatus.signedOut => (
        'guest',
        'Not signed in',
        null,
        'Sign in to log boops and earn XP.',
      ),
      AuthStatus.guest => (
        'guest',
        'Guest',
        null,
        'Browsing as a guest. Locations show to about 200 m.',
      ),
      AuthStatus.member => (
        profile.value?.displayName ??
            profile.value?.handle ??
            session.email ??
            'caretaker',
        profile.isLoading ? 'Loading' : (verified ? 'Verified' : 'Unverified'),
        verified ? p.safe : p.caution,
        profile.hasError
            ? 'Could not load your profile. Check your connection.'
            : verified
            ? 'Verified caretaker: you see exact recent pins.'
            : 'Locations show to about 200 m until a verified caretaker '
                  'vouches for you.',
      ),
    };
    final xp = member ? (profile.value?.xp ?? 0) : 0;

    return HudCard(
      title: member ? 'Caretaker' : 'Guest caretaker',
      status: status,
      statusColor: statusColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const MascotSlot(kind: PetKind.cat, size: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LowxpType.heading.copyWith(color: p.highlight),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      note,
                      style: LowxpType.body.copyWith(
                        color: p.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Levels need a curve that is not decided yet, so the bar stays at
          // LV 01 and only the XP total is real.
          PixelProgressBar(
            value: 0,
            level: 1,
            label: '$xp XP',
            semanticLabel: 'Caretaker XP',
          ),
          const SizedBox(height: 14),
          PixelProgressBar(
            value: 0,
            label: 'CARE STREAK · 0 DAYS',
            color: p.safe,
            semanticLabel: 'Care streak',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (!member)
                Expanded(
                  child: OffsetTactileButton(
                    label: 'SIGN IN',
                    variant: OffsetTactileVariant.rose,
                    expand: true,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onPressed: () => context.push(BoopRoutes.signIn),
                  ),
                ),
              if (!member && session.hasSession) const SizedBox(width: 12),
              if (session.hasSession)
                Expanded(
                  child: OffsetTactileButton(
                    label: 'SIGN OUT',
                    variant: OffsetTactileVariant.ghost,
                    expand: true,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onPressed: () async {
                      try {
                        await ref.read(authRepositoryProvider).signOut();
                      } on AuthFailure catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(e.message)));
                      }
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeCard extends ConsumerWidget {
  const _ThemeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = LowxpPalette.of(context);
    final mode = ref.watch(lowxpModeProvider);
    return HudCard(
      title: 'Studio theme',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dusk is the default. Warm Paper is easier in daylight.',
            style: LowxpType.body.copyWith(color: p.muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (i, m) in LowxpMode.values.indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: OffsetTactileButton(
                    label: m.label,
                    variant: m == mode
                        ? OffsetTactileVariant.rose
                        : OffsetTactileVariant.ghost,
                    expand: true,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    semanticLabel: 'Use ${m.label.toLowerCase()} theme',
                    onPressed: () =>
                        ref.read(lowxpModeProvider.notifier).set(m),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow(this.topic);
  final String topic;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(Icons.pets_rounded, size: 16, color: p.peach),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              topic,
              style: LowxpType.body.copyWith(color: p.text, fontSize: 13),
            ),
          ),
          const HudTag('SOON'),
        ],
      ),
    );
  }
}
