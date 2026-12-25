import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/expandable_nav_bar.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_state.dart';
import '../application/account_controller.dart';

/// UI_V2 Account hub screen with grouped tonal cards and floating nav capsule.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider);
    final navReserve = MediaQuery.paddingOf(context).bottom + 88.0;

    final heading = session.isAuthenticated
        ? (session.displayName ?? session.phoneE164 ?? l10n.accountTitle)
        : l10n.accountGuestLabel;

    return Scaffold(
      backgroundColor: c.bg,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.fromLTRB(
                V2Space.screenMargin,
                V2Space.sm,
                V2Space.screenMargin,
                navReserve + 24,
              ),
              children: [
                Text(l10n.accountTitle, style: tt.displaySmall),
                const SizedBox(height: V2Space.gap),
                TonalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(heading, style: tt.headlineSmall),
                      const SizedBox(height: 4),
                      Text(l10n.accountLocationNote, style: tt.bodySmall),
                      if (!session.isAuthenticated) ...[
                        const SizedBox(height: V2Space.cardPadding),
                        PrimaryButton(
                          label: l10n.savedSignInCta,
                          onPressed: () => context.push('/login'),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: V2Space.xl),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(l10n.accountSectionPreferences, style: tt.bodySmall),
                ),
                TonalCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      _MenuTile(
                        icon: Icons.flag_outlined,
                        title: l10n.accountMenuReports,
                        onTap: () => context.push('/reports'),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18),
                        child: ReceiptDivider(),
                      ),
                      _MenuTile(
                        icon: Icons.privacy_tip_outlined,
                        title: l10n.accountMenuPrivacy,
                        onTap: () => context.push('/privacy'),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18),
                        child: ReceiptDivider(),
                      ),
                      _MenuTile(
                        icon: Icons.language_rounded,
                        title: l10n.accountMenuLanguage,
                        subtitle: l10n.languageEnglish,
                        onTap: () => context.push('/language'),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18),
                        child: ReceiptDivider(),
                      ),
                      _MenuTile(
                        icon: Icons.support_agent_outlined,
                        title: l10n.accountMenuSupport,
                        onTap: () => context.push('/support'),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18),
                        child: ReceiptDivider(),
                      ),
                      _MenuTile(
                        icon: Icons.description_outlined,
                        title: l10n.accountMenuTerms,
                        onTap: () => context.push('/terms'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: V2Space.gap),
                TonalCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      _MenuTile(
                        icon: Icons.delete_outline_rounded,
                        title: l10n.accountMenuDelete,
                        color: c.error,
                        onTap: () => context.push('/delete-account'),
                      ),
                      if (session.isAuthenticated) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 18),
                          child: ReceiptDivider(),
                        ),
                        _MenuTile(
                          icon: Icons.logout_rounded,
                          title: l10n.accountMenuSignOut,
                          onTap: () async {
                            await ref.read(accountRepositoryProvider).logout();
                            ref.read(sessionProvider.notifier).signOutToGuest();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.accountSignOutDone)),
                            );
                            context.go('/welcome');
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: navReserve,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [c.bg.withValues(alpha: 0.0), c.bg, c.bg],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ExpandableNavBar(
        selectedIndex: 3,
        sessionOverride: session,
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.color,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    return ListTile(
      leading: Icon(icon, color: color ?? c.text),
      title: Text(title, style: tt.bodyLarge?.copyWith(color: color ?? c.text)),
      subtitle: subtitle != null ? Text(subtitle!, style: tt.bodySmall) : null,
      trailing: Icon(Icons.chevron_right_rounded, color: c.muted),
      onTap: onTap,
    );
  }
}

class PrivacyLocationScreen extends ConsumerWidget {
  const PrivacyLocationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider);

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
                    l10n.privacyTitle,
                    style: tt.displaySmall,
                    softWrap: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: V2Space.xl),
            TonalCard(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.privacyLocationToggleTitle, style: tt.titleMedium),
                subtitle: Text(
                  l10n.privacyLocationToggleSubtitle,
                  style: tt.bodySmall,
                ),
                value: session.locationPermissionGranted,
                onChanged: (v) =>
                    ref.read(sessionProvider.notifier).setLocationGranted(v),
              ),
            ),
            const SizedBox(height: V2Space.gap),
            TonalCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.privacyExportTitle, style: tt.headlineSmall),
                  const SizedBox(height: 4),
                  Text(l10n.privacyExportSubtitle, style: tt.bodySmall),
                  const SizedBox(height: V2Space.gap),
                  SecondaryButton(
                    label: l10n.privacyExportCta,
                    icon: Icons.download_outlined,
                    onPressed: () async {
                      final res = await ref
                          .read(accountRepositoryProvider)
                          .requestDataExport();
                      if (!context.mounted) return;
                      final msg = res.ok
                          ? l10n.privacyExportQueued
                          : (res.notConfigured
                              ? l10n.homeNoApiConfigured
                              : (res.requiresSignIn
                                  ? l10n.privacyExportSignIn
                                  : l10n.stateError));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(msg)),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Terms & Privacy placeholder — NEVER invents legal text.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            V2Space.screenMargin,
            V2Space.sm,
            V2Space.screenMargin,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      l10n.termsTitle,
                      style: tt.displaySmall,
                      softWrap: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: V2Space.xl),
              TonalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InfoPill(
                      label: l10n.termsTbdBadge,
                      toneColor: c.warning,
                      backgroundColor:
                          V2Effects.tonalTint(c.warning, c.raised, alpha: 0.14),
                    ),
                    const SizedBox(height: V2Space.gap),
                    Text(l10n.termsDraftBody, style: tt.bodyLarge),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key, this.onDeleted});

  final VoidCallback? onDeleted;

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  bool _acknowledged = false;
  bool _deleting = false;
  ScreenDataState? _errorState;
  String? _errorMsg;

  Future<void> _confirmAndDelete(AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteAccountDialogTitle),
        content: Text(l10n.deleteAccountDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.garageCancelCta),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.deleteAccountCta),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _deleting = true;
      _errorState = null;
      _errorMsg = null;
    });
    final res = await ref.read(accountRepositoryProvider).deleteAccount();
    if (!mounted) return;
    if (res.ok) {
      ref.read(sessionProvider.notifier).signOutToGuest();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.deleteAccountDone)),
      );
      if (widget.onDeleted != null) {
        widget.onDeleted!();
      } else {
        context.go('/welcome');
      }
    } else if (res.notConfigured) {
      setState(() {
        _deleting = false;
        _errorState = ScreenDataState.error;
        _errorMsg = l10n.homeNoApiConfigured;
      });
    } else if (res.isOffline) {
      setState(() {
        _deleting = false;
        _errorState = ScreenDataState.offline;
      });
    } else {
      setState(() {
        _deleting = false;
        _errorState = ScreenDataState.error;
        _errorMsg = res.errorMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final isAuthenticated =
        ref.watch(sessionProvider.select((s) => s.isAuthenticated));

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            V2Space.screenMargin,
            V2Space.sm,
            V2Space.screenMargin,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      l10n.deleteAccountTitle,
                      style: tt.displaySmall,
                      softWrap: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: V2Space.xl),
              TonalCard(
                child: Text(
                  l10n.deleteAccountWarning,
                  style: tt.bodyLarge?.copyWith(color: c.error),
                ),
              ),
              const SizedBox(height: V2Space.cardPadding),
              if (!isAuthenticated) ...[
                Text(l10n.deleteAccountGuestNote, style: tt.bodyMedium),
                const SizedBox(height: V2Space.gap),
                PrimaryButton(
                  label: l10n.savedSignInCta,
                  expand: true,
                  onPressed: () => context.push('/login'),
                ),
              ] else ...[
                TonalCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _acknowledged,
                    onChanged: (v) =>
                        setState(() => _acknowledged = v ?? false),
                    title: Text(l10n.deleteAccountConfirmCheck),
                  ),
                ),
                if (_errorState != null) ...[
                  const SizedBox(height: V2Space.gap),
                  DataStateView(
                    state: _errorState!,
                    customMessage: _errorMsg,
                  ),
                ],
                const SizedBox(height: V2Space.xl),
                PrimaryButton(
                  label: l10n.deleteAccountCta,
                  expand: true,
                  onPressed: (!_acknowledged || _deleting)
                      ? null
                      : () => _confirmAndDelete(l10n),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
