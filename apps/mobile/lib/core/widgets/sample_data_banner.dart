import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_tokens.dart';
import 'app_chips.dart';

/// Compact dev-only indicator marking sample fixture data with a small "Sample" chip.
class SampleDataBanner extends StatelessWidget {
  const SampleDataBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      label: '${l10n.sampleDataBanner}, ${l10n.sampleDataTag}',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(V2Radii.pill),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SampleChip(tooltip: l10n.sampleDataTooltip),
              const SizedBox(width: V2Space.sm),
              Text(
                '${l10n.sampleDataBanner} · ',
                maxLines: 1,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: c.warning),
              ),
              Text(
                l10n.sampleDataTag,
                maxLines: 1,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
