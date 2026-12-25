import 'package:brand_config/brand_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_state.dart';

const _brand = BrandConfig();

/// UI_V2 Splash screen backed by packages/brand-config display name & tagline.
/// Avoids uncancelled timers so TalkBack users control navigation cleanly.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.onContinue});

  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(V2Space.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(V2Radii.tile),
                  gradient: V2Effects.accentGradient,
                  boxShadow: V2Effects.selectedHalo(c.accent),
                ),
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: Icon(
                    Icons.ev_station_rounded,
                    color: c.onAccent,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(_brand.displayName, style: tt.displaySmall),
              const SizedBox(height: V2Space.sm),
              Text(
                l10n.splashTagline,
                style: tt.bodyLarge?.copyWith(color: c.muted),
              ),
              const Spacer(),
              PrimaryButton(
                label: l10n.splashContinueCta,
                expand: true,
                onPressed: onContinue ?? () => context.go('/welcome'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(V2Space.screenMargin),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.sizeOf(context).height -
                  MediaQuery.paddingOf(context).vertical -
                  (V2Space.screenMargin * 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 36),
                    Text(_brand.displayName, style: tt.displaySmall),
                    const SizedBox(height: V2Space.sm),
                    Text(
                      _brand.tagline,
                      style: tt.bodyLarge?.copyWith(color: c.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PrimaryButton(
                      label: l10n.welcomeSignInCta,
                      expand: true,
                      onPressed: () => context.go('/login'),
                    ),
                    const SizedBox(height: V2Space.gap),
                    SecondaryButton(
                      label: l10n.welcomeGuestCta,
                      expand: true,
                      onPressed: () {
                        ref.read(sessionProvider.notifier).continueAsGuest();
                        context.go('/location-rationale');
                      },
                    ),
                    const SizedBox(height: V2Space.sm),
                    Wrap(
                      spacing: V2Space.gap,
                      runSpacing: V2Space.xs,
                      children: [
                        TextButton(
                          onPressed: () => context.push('/intro'),
                          child: Text(l10n.welcomeIntroCta),
                        ),
                        TextButton(
                          onPressed: () => context.push('/language'),
                          child: Text(l10n.welcomeLanguageCta),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, this.onDone});

  final VoidCallback? onDone;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finish() {
    if (widget.onDone != null) {
      widget.onDone!();
    } else {
      context.go('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    final slides = <(IconData, String, String, Color)>[
      (Icons.check_circle_outline_rounded, l10n.introTitle1, l10n.introBody1, c.accent),
      (Icons.schedule_rounded, l10n.introTitle2, l10n.introBody2, c.warning),
      (Icons.receipt_long_outlined, l10n.introTitle3, l10n.introBody3, c.text),
    ];

    final isLast = _pageIndex == slides.length - 1;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(V2Space.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.introStepIndicator(_pageIndex + 1, slides.length),
                      style: withTabularFigures(tt.bodySmall!),
                      softWrap: true,
                    ),
                  ),
                  const SizedBox(width: V2Space.sm),
                  TextButton(
                    onPressed: _finish,
                    child: Text(l10n.introSkipCta),
                  ),
                ],
              ),
              const SizedBox(height: V2Space.gap),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (i) => setState(() => _pageIndex = i),
                  itemBuilder: (_, i) {
                    final (icon, title, body, tint) = slides[i];
                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: V2Space.sm),
                      child: TonalCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: V2Effects.tonalTint(tint, c.raised),
                                borderRadius:
                                    BorderRadius.circular(V2Radii.tile),
                              ),
                              child: Icon(icon, size: 30, color: tint),
                            ),
                            const SizedBox(height: 20),
                            Text(title, style: tt.displaySmall),
                            const SizedBox(height: V2Space.gap),
                            Text(
                              body,
                              style: tt.bodyLarge?.copyWith(color: c.muted),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: V2Space.gap),
              Row(
                children: [
                  for (int i = 0; i < slides.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    AnimatedContainer(
                      duration: context.evMotionDuration(V2Motion.durationMs),
                      height: 5,
                      width: i == _pageIndex ? 28 : 10,
                      decoration: BoxDecoration(
                        color: i == _pageIndex ? c.accent : c.raised,
                        borderRadius: BorderRadius.circular(V2Radii.pill),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: isLast ? l10n.introDoneCta : l10n.introNextCta,
                expand: true,
                onPressed: isLast
                    ? _finish
                    : () => _pageController.nextPage(
                          duration: context.evMotionDuration(V2Motion.durationMs),
                          curve: V2Motion.ease,
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Language picker — offers ONLY fully translated languages (English only in V1).
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final current = ref.watch(sessionProvider).languageCode;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            V2Space.screenMargin,
            V2Space.sm,
            V2Space.screenMargin,
            24,
          ),
          children: [
            Row(
              children: [
                RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  backgroundColor: c.card,
                  semanticLabel:
                      MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/profile');
                    }
                  },
                ),
                const SizedBox(width: V2Space.gap),
                Expanded(
                  child: Text(
                    l10n.languageTitle,
                    style: tt.displaySmall,
                    softWrap: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: V2Space.xl),
            TonalCard(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: RadioGroup<String>(
                groupValue: current,
                onChanged: (v) {
                  if (v != null) {
                    ref.read(sessionProvider.notifier).setLanguage(v);
                  }
                  if (context.canPop()) context.pop();
                },
                child: RadioListTile<String>(
                  value: 'en',
                  title: Text(l10n.languageEnglish, style: tt.titleMedium),
                  subtitle: Text(l10n.languageEnglishNote, style: tt.bodySmall),
                ),
              ),
            ),
            const SizedBox(height: V2Space.gap),
            Text(l10n.languageOnlyTranslatedNote, style: tt.bodySmall),
          ],
        ),
      ),
    );
  }
}

class LocationRationaleScreen extends ConsumerWidget {
  const LocationRationaleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(V2Space.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RoundIconButton(
                icon: Icons.arrow_back_rounded,
                backgroundColor: c.card,
                semanticLabel:
                    MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/welcome');
                  }
                },
              ),
              const SizedBox(height: 24),
              TonalCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: V2Effects.tonalTint(c.accent, c.raised),
                        borderRadius: BorderRadius.circular(V2Radii.tile),
                      ),
                      child: Icon(
                        Icons.location_on_outlined,
                        size: 30,
                        color: c.accent,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(l10n.locationHeadline, style: tt.displaySmall),
                    const SizedBox(height: V2Space.gap),
                    Text(
                      l10n.locationBody,
                      style: tt.bodyLarge?.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: l10n.locationAllowCta,
                expand: true,
                onPressed: () {
                  ref.read(sessionProvider.notifier).setLocationGranted(true);
                  context.go('/home');
                },
              ),
              const SizedBox(height: V2Space.gap),
              SecondaryButton(
                label: l10n.locationManualCta,
                expand: true,
                onPressed: () {
                  ref.read(sessionProvider.notifier).setLocationGranted(false);
                  context.go('/search');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
