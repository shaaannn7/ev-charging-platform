import 'package:flutter/material.dart';

import '../../../../core/domain/charging_models.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/discovery_models.dart';

/// UI_V2 tonal borderless discovery filter sheet covering all 7 dimensions:
/// compatibility, connector, AC/DC, min kW, availability, operator, freshness.
class StationFiltersSheet extends StatefulWidget {
  const StationFiltersSheet({
    super.key,
    required this.initialFilters,
    required this.availableConnectors,
    required this.availableOperators,
    required this.onApply,
  });

  final StationFilterState initialFilters;
  final List<String> availableConnectors;
  final List<String> availableOperators;
  final ValueChanged<StationFilterState> onApply;

  @override
  State<StationFiltersSheet> createState() => _StationFiltersSheetState();
}

class _StationFiltersSheetState extends State<StationFiltersSheet> {
  static const _powerThresholds = <double>[3.3, 7.2, 22, 50, 120];
  late StationFilterState _draft = widget.initialFilters;

  Set<T> _toggle<T>(Set<T> source, T item) {
    final next = Set<T>.from(source);
    if (!next.add(item)) next.remove(item);
    return next;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    String verdictLabel(CompatibilityVerdict v) => switch (v) {
          CompatibilityVerdict.compatible => l10n.statusFitsYourEv,
          CompatibilityVerdict.conditional => l10n.statusCheckConditions,
          CompatibilityVerdict.incompatible => l10n.statusWontFit,
          CompatibilityVerdict.unknown => l10n.statusNotVerified,
        };

    String availabilityLabel(AvailabilityKind a) => switch (a) {
          AvailabilityKind.available => l10n.availabilityAvailableNow,
          AvailabilityKind.occupied => l10n.availabilityOccupied,
          AvailabilityKind.outOfOrder => l10n.availabilityOutOfOrder,
          AvailabilityKind.offline => l10n.availabilityOffline,
          AvailabilityKind.unknown => l10n.availabilityUnknown,
        };

    String freshnessLabel(FreshnessKind fr) => switch (fr) {
          FreshnessKind.live => l10n.freshnessLive,
          FreshnessKind.recentlyUpdated => l10n.freshnessRecentlyUpdated,
          FreshnessKind.outdated => l10n.freshnessOutdated,
          FreshnessKind.userReported => l10n.freshnessUserReported,
          FreshnessKind.unverified => l10n.freshnessUnverified,
        };

    String fmtKw(double kw) =>
        kw % 1 == 0 ? kw.toStringAsFixed(0) : kw.toStringAsFixed(1);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                V2Space.screenMargin,
                0,
                V2Space.screenMargin,
                V2Space.sm,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(l10n.filtersSheetTitle, style: tt.headlineSmall),
              ),
            ),
            const ReceiptDivider(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(V2Space.screenMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _GroupHeader(title: l10n.filtersGroupCompatibility),
                    Wrap(
                      spacing: V2Space.sm,
                      runSpacing: V2Space.sm,
                      children: [
                        for (final v in CompatibilityVerdict.values)
                          FilterChip(
                            label: Text(verdictLabel(v)),
                            selected: _draft.compatibilities.contains(v),
                            onSelected: (_) => setState(
                              () => _draft = _draft.copyWith(
                                compatibilities:
                                    _toggle(_draft.compatibilities, v),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: V2Space.cardPadding),
                    _GroupHeader(title: l10n.filtersGroupConnector),
                    if (widget.availableConnectors.isEmpty)
                      Text(l10n.filtersNoConnectors, style: tt.bodySmall)
                    else
                      Wrap(
                        spacing: V2Space.sm,
                        runSpacing: V2Space.sm,
                        children: [
                          for (final conn in widget.availableConnectors)
                            FilterChip(
                              label: Text(conn),
                              selected: _draft.connectors.contains(conn),
                              onSelected: (_) => setState(
                                () => _draft = _draft.copyWith(
                                  connectors: _toggle(_draft.connectors, conn),
                                ),
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(height: V2Space.cardPadding),
                    _GroupHeader(title: l10n.filtersGroupPowerMode),
                    Wrap(
                      spacing: V2Space.sm,
                      runSpacing: V2Space.sm,
                      children: [
                        FilterChip(
                          label: Text(l10n.standardChargingAc),
                          selected: _draft.currentModes.contains('AC'),
                          onSelected: (_) => setState(
                            () => _draft = _draft.copyWith(
                              currentModes: _toggle(_draft.currentModes, 'AC'),
                            ),
                          ),
                        ),
                        FilterChip(
                          label: Text(l10n.fastChargingDc),
                          selected: _draft.currentModes.contains('DC'),
                          onSelected: (_) => setState(
                            () => _draft = _draft.copyWith(
                              currentModes: _toggle(_draft.currentModes, 'DC'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: V2Space.cardPadding),
                    _GroupHeader(title: l10n.filtersGroupMinPower),
                    Wrap(
                      spacing: V2Space.sm,
                      runSpacing: V2Space.sm,
                      children: [
                        ChoiceChip(
                          label: Text(l10n.filtersAnyPower),
                          selected: _draft.minPowerKw == null,
                          onSelected: (_) => setState(
                            () => _draft = _draft.copyWith(clearMinPower: true),
                          ),
                        ),
                        for (final kw in _powerThresholds)
                          ChoiceChip(
                            label: Text(
                              l10n.filtersMinPowerFormat(fmtKw(kw)),
                              style: withTabularFigures(tt.labelMedium!),
                            ),
                            selected: _draft.minPowerKw == kw,
                            onSelected: (_) => setState(
                              () => _draft = _draft.copyWith(minPowerKw: kw),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: V2Space.cardPadding),
                    _GroupHeader(title: l10n.filtersGroupAvailability),
                    Wrap(
                      spacing: V2Space.sm,
                      runSpacing: V2Space.sm,
                      children: [
                        for (final a in AvailabilityKind.values)
                          FilterChip(
                            label: Text(availabilityLabel(a)),
                            selected: _draft.availabilities.contains(a),
                            onSelected: (_) => setState(
                              () => _draft = _draft.copyWith(
                                availabilities:
                                    _toggle(_draft.availabilities, a),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: V2Space.cardPadding),
                    _GroupHeader(title: l10n.filtersGroupOperator),
                    if (widget.availableOperators.isEmpty)
                      Text(l10n.filtersNoOperators, style: tt.bodySmall)
                    else
                      Wrap(
                        spacing: V2Space.sm,
                        runSpacing: V2Space.sm,
                        children: [
                          for (final op in widget.availableOperators)
                            FilterChip(
                              label: Text(op),
                              selected: _draft.operators.contains(op),
                              onSelected: (_) => setState(
                                () => _draft = _draft.copyWith(
                                  operators: _toggle(_draft.operators, op),
                                ),
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(height: V2Space.cardPadding),
                    _GroupHeader(title: l10n.filtersGroupFreshness),
                    Wrap(
                      spacing: V2Space.sm,
                      runSpacing: V2Space.sm,
                      children: [
                        for (final fr in FreshnessKind.values)
                          FilterChip(
                            label: Text(freshnessLabel(fr)),
                            selected: _draft.freshnessLevels.contains(fr),
                            onSelected: (_) => setState(
                              () => _draft = _draft.copyWith(
                                freshnessLevels:
                                    _toggle(_draft.freshnessLevels, fr),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: c.card,
              padding: const EdgeInsets.fromLTRB(
                V2Space.screenMargin,
                V2Space.gap,
                V2Space.screenMargin,
                V2Space.cardPadding,
              ),
              child: Wrap(
                spacing: V2Space.sm,
                runSpacing: V2Space.sm,
                children: [
                  SecondaryButton(
                    label: l10n.filtersClearAll,
                    onPressed: () => setState(
                      () => _draft = const StationFilterState(),
                    ),
                  ),
                  PrimaryButton(
                    label: l10n.filtersApplyCount(_draft.activeCount),
                    onPressed: () {
                      widget.onApply(_draft);
                      Navigator.of(context).pop();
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

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: V2Space.sm),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
