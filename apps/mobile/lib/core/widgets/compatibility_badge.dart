import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../domain/charging_models.dart';
import '../theme/app_tokens.dart';

/// Displays a pre-computed compatibility verdict (UI never calculates fit).
/// Tonal borderless pill pairing icon + plain-language word + semantic color.
class CompatibilityBadge extends StatelessWidget {
  const CompatibilityBadge({super.key, required this.verdict});

  final CompatibilityVerdict verdict;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;

    final (IconData icon, String label, Color fg) = switch (verdict) {
      CompatibilityVerdict.compatible => (
          Icons.check_circle_rounded,
          l10n.statusFitsYourEv,
          c.accent,
        ),
      CompatibilityVerdict.conditional => (
          Icons.warning_amber_rounded,
          l10n.statusCheckConditions,
          c.warning,
        ),
      CompatibilityVerdict.incompatible => (
          Icons.cancel_rounded,
          l10n.statusWontFit,
          c.error,
        ),
      CompatibilityVerdict.unknown => (
          Icons.help_outline_rounded,
          l10n.statusNotVerified,
          c.muted,
        ),
    };

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: V2Effects.tonalTint(fg, c.raised, alpha: 0.14),
          borderRadius: BorderRadius.circular(V2Radii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                softWrap: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
