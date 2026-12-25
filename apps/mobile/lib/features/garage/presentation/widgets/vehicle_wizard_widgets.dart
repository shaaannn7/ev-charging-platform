import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/vehicle_models.dart';
import 'vehicle_silhouette.dart';

class VehicleWizardProgress extends StatelessWidget {
  const VehicleWizardProgress({super.key, required this.step});

  final AddVehicleStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final index = AddVehicleStep.values.indexOf(step);
    final label = switch (step) {
      AddVehicleStep.make => l10n.addVehicleStepMake,
      AddVehicleStep.model => l10n.addVehicleStepModel,
      AddVehicleStep.variant => l10n.addVehicleStepVariant,
      AddVehicleStep.confirm => l10n.addVehicleStepConfirm,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.addVehicleStepProgress(
            index + 1,
            AddVehicleStep.values.length,
            label,
          ),
          style: withTabularFigures(tt.labelMedium!.copyWith(color: c.muted)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (int i = 0; i < AddVehicleStep.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: i <= index ? c.accent : c.raised,
                    borderRadius: BorderRadius.circular(V2Radii.pill),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class VehicleOptionTile extends StatelessWidget {
  const VehicleOptionTile({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailingBadge,
  });

  final String title;
  final String? subtitle;
  final Widget? trailingBadge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: V2Space.gap),
      child: TonalCard(
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: tt.headlineSmall),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: tt.bodySmall),
                  ],
                  if (trailingBadge != null) ...[
                    const SizedBox(height: 8),
                    trailingBadge!,
                  ],
                ],
              ),
            ),
            const SizedBox(width: V2Space.sm),
            Icon(Icons.chevron_right_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }
}

class VehicleConfirmPanel extends StatelessWidget {
  const VehicleConfirmPanel({
    super.key,
    required this.variant,
    required this.onConfirm,
  });

  final VehicleVariant variant;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final stackTiles = textScale >= 1.5 || MediaQuery.sizeOf(context).width < 360;

    String categoryLabel(VehicleCategory cat) => switch (cat) {
          VehicleCategory.twoWheeler => l10n.addVehicleCategoryTwoWheeler,
          VehicleCategory.threeWheeler => l10n.addVehicleCategoryThreeWheeler,
          VehicleCategory.fourWheeler => l10n.addVehicleCategoryFourWheeler,
        };

    String fmtKw(double? kw) => kw == null
        ? l10n.addVehicleNotListed
        : '${kw % 1 == 0 ? kw.toStringAsFixed(0) : kw.toStringAsFixed(1)} kW';

    String fmtKwh(double? kwh) => kwh == null
        ? l10n.addVehicleNotListed
        : '${kwh % 1 == 0 ? kwh.toStringAsFixed(0) : kwh.toStringAsFixed(1)} kWh';

    final tBattery = StatTile(
      icon: Icons.battery_charging_full_rounded,
      iconColor: c.muted,
      label: 'Battery kWh',
      value: fmtKwh(variant.batteryKwh),
    );
    final tAc = StatTile(
      icon: Icons.power_outlined,
      iconColor: c.accent,
      label: 'Max AC kW',
      value: fmtKw(variant.maxAcKw),
    );
    final tDc = StatTile(
      icon: Icons.bolt_rounded,
      iconColor: c.accent,
      label: 'Max DC kW',
      value: fmtKw(variant.maxDcKw),
    );
    final tConn = StatTile(
      icon: Icons.ev_station_rounded,
      iconColor: c.muted,
      label: 'Connector',
      value: variant.connectorLabels.isNotEmpty
          ? variant.connectorLabels.first
          : l10n.addVehicleNotListed,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TonalCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VehicleSilhouette(
                category: variant.category,
                showPedestalRing: true,
                width: double.infinity,
                height: stackTiles ? 132 : 168,
              ),
              const SizedBox(height: V2Space.sm),
              Text(variant.displayLabel, style: tt.headlineSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: V2Space.sm,
                runSpacing: V2Space.xs,
                children: [
                  InfoPill(label: categoryLabel(variant.category)),
                  InfoPill(
                    label: variant.isVerified
                        ? l10n.addVehicleVerifiedBadge
                        : l10n.unverifiedSpecBadge,
                    toneColor: variant.isVerified ? c.accent : c.warning,
                    backgroundColor: V2Effects.tonalTint(
                      variant.isVerified ? c.accent : c.warning,
                      c.raised,
                      alpha: 0.14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: V2Space.gap),
              if (stackTiles) ...[
                tBattery,
                const SizedBox(height: V2Space.sm),
                tAc,
                const SizedBox(height: V2Space.sm),
                tDc,
                const SizedBox(height: V2Space.sm),
                tConn,
              ] else ...[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: tBattery),
                      const SizedBox(width: V2Space.sm),
                      Expanded(child: tAc),
                    ],
                  ),
                ),
                const SizedBox(height: V2Space.sm),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: tDc),
                      const SizedBox(width: V2Space.sm),
                      Expanded(child: tConn),
                    ],
                  ),
                ),
              ],
              if (!variant.isVerified) ...[
                const SizedBox(height: V2Space.gap),
                Text(
                  l10n.addVehicleUnverifiedDisclaimer,
                  style: tt.bodySmall?.copyWith(color: c.warning),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: V2Space.cardPadding),
        PrimaryButton(
          label: l10n.addVehicleConfirmCta,
          icon: Icons.check_rounded,
          expand: true,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}
