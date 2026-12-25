import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_controller.dart';
import '../auth_state.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.onOtpRequested});

  final VoidCallback? onOtpRequested;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(() => _localError = l10n.loginPhoneError);
      return;
    }
    setState(() => _localError = null);
    final ok = await ref.read(authControllerProvider.notifier).requestOtp(digits);
    if (!mounted || !ok) return;
    if (widget.onOtpRequested != null) {
      widget.onOtpRequested!();
    } else {
      context.push('/otp');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final auth = ref.watch(authControllerProvider);
    final tt = Theme.of(context).textTheme;
    final isLoading = auth.dataState == ScreenDataState.loading;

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
                        context.go('/welcome');
                      }
                    },
                  ),
                  const SizedBox(width: V2Space.gap),
                  Expanded(
                    child: Text(l10n.loginTitle, style: tt.displaySmall),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(l10n.loginPhoneLabel, style: tt.titleMedium),
              const SizedBox(height: V2Space.sm),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: InputDecoration(
                  filled: true,
                  fillColor: c.card,
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 0, minHeight: 0),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 8),
                    child: Text(
                      '+91',
                      style: withTabularFigures(
                        tt.bodyLarge!.copyWith(color: c.text),
                      ),
                    ),
                  ),
                  hintText: l10n.loginPhoneHint,
                  errorText: _localError,
                ),
              ),
              if (auth.dataState == ScreenDataState.error ||
                  auth.dataState == ScreenDataState.offline) ...[
                const SizedBox(height: V2Space.gap),
                DataStateView(
                  state: auth.dataState,
                  customMessage:
                      auth.notConfigured ? l10n.homeNoApiConfigured : auth.errorText,
                ),
              ],
              const SizedBox(height: V2Space.xl),
              PrimaryButton(
                label: l10n.loginSendOtpCta,
                expand: true,
                onPressed: isLoading ? null : _submit,
              ),
              const SizedBox(height: V2Space.sm),
              Center(
                child: TextButton(
                  onPressed: () {
                    ref.read(sessionProvider.notifier).continueAsGuest();
                    context.go('/location-rationale');
                  },
                  child: Text(l10n.loginGuestLink),
                ),
              ),
              const SizedBox(height: V2Space.gap),
              Text(l10n.loginTermsNote, style: tt.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, this.onVerified});

  final VoidCallback? onVerified;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpController = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context)!;
    final code = _otpController.text.trim();
    if (code.length != 6) {
      setState(() => _localError = l10n.otpInvalidError);
      return;
    }
    setState(() => _localError = null);
    final ok = await ref.read(authControllerProvider.notifier).verifyOtp(code);
    if (!mounted || !ok) return;
    if (widget.onVerified != null) {
      widget.onVerified!();
    } else {
      context.go('/profile-setup');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final auth = ref.watch(authControllerProvider);
    final isLoading = auth.dataState == ScreenDataState.loading;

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
                        context.go('/login');
                      }
                    },
                  ),
                  const SizedBox(width: V2Space.gap),
                  Expanded(
                    child: Text(l10n.otpTitle, style: tt.displaySmall),
                  ),
                ],
              ),
              const SizedBox(height: V2Space.xl),
              // Borderless tonal sandbox OTP notice
              if (auth.isSandbox) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(V2Space.cardPadding),
                  margin: const EdgeInsets.only(bottom: V2Space.gap),
                  decoration: BoxDecoration(
                    color: V2Effects.tonalTint(c.warning, c.card, alpha: 0.14),
                    borderRadius: BorderRadius.circular(V2Radii.card),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.science_outlined, size: 18, color: c.warning),
                      const SizedBox(width: V2Space.sm),
                      Expanded(
                        child: Text(
                          l10n.otpSandboxBanner,
                          style: tt.bodySmall?.copyWith(color: c.warning),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Text(
                l10n.otpSentTo(
                  auth.phoneE164.isEmpty ? '+91' : auth.phoneE164,
                ),
                style: tt.bodyMedium,
              ),
              const SizedBox(height: V2Space.gap),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(
                  filled: true,
                  fillColor: c.card,
                  hintText: l10n.otpCodeHint,
                  errorText: _localError,
                ),
              ),
              if (auth.dataState == ScreenDataState.error ||
                  auth.dataState == ScreenDataState.offline) ...[
                const SizedBox(height: V2Space.gap),
                DataStateView(
                  state: auth.dataState,
                  customMessage:
                      auth.notConfigured ? l10n.homeNoApiConfigured : auth.errorText,
                ),
              ],
              const SizedBox(height: V2Space.xl),
              PrimaryButton(
                label: l10n.otpVerifyCta,
                expand: true,
                onPressed: isLoading ? null : _verify,
              ),
              const SizedBox(height: V2Space.sm),
              Center(
                child: TextButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final digits = auth.phoneE164.replaceAll('+91', '');
                          await ref
                              .read(authControllerProvider.notifier)
                              .requestOtp(digits);
                          if (!mounted) return;
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.otpResentNotice)),
                          );
                        },
                  child: Text(l10n.otpResendCta),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key, this.onCompleted});

  final VoidCallback? onCompleted;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    await ref
        .read(authControllerProvider.notifier)
        .saveDisplayName(_nameController.text);
    if (!mounted) return;
    if (widget.onCompleted != null) {
      widget.onCompleted!();
    } else {
      context.go('/location-rationale');
    }
  }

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
              Text(l10n.profileSetupTitle, style: tt.displaySmall),
              const SizedBox(height: V2Space.sm),
              Text(
                l10n.profileSetupSubtitle,
                style: tt.bodyMedium?.copyWith(color: c.muted),
              ),
              const SizedBox(height: V2Space.xl),
              Text(l10n.profileSetupNameLabel, style: tt.titleMedium),
              const SizedBox(height: V2Space.sm),
              TextField(
                controller: _nameController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: c.card,
                  hintText: l10n.profileSetupNameHint,
                ),
              ),
              const SizedBox(height: V2Space.gap),
              Text(l10n.profileSetupLegalNote, style: tt.bodySmall),
              const SizedBox(height: V2Space.xl),
              PrimaryButton(
                label: l10n.profileSetupContinueCta,
                expand: true,
                onPressed: _continue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
