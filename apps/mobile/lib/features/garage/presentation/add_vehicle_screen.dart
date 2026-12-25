import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../application/add_vehicle_controller.dart';
import '../application/garage_controller.dart';
import '../domain/vehicle_models.dart';
import 'widgets/vehicle_wizard_widgets.dart';

/// UI_V2 Add Vehicle Wizard (Make -> Model -> Variant -> Confirm).
/// Zero solid AppBar, tonal borderless cards & pill search, round back button,
/// and real transparent vehicle render on the Confirm stage.
class AddVehicleScreen extends ConsumerStatefulWidget {
  const AddVehicleScreen({
    super.key,
    this.debugStateOverride,
    this.onVehicleConfirmed,
  });

  /// Strictly passed from dev flavor wrapper; always null in release builds.
  final ScreenDataState? debugStateOverride;
  final ValueChanged<VehicleVariant>? onVehicleConfirmed;

  @override
  ConsumerState<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends ConsumerState<AddVehicleScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleBack() {
    final handled = ref.read(addVehicleControllerProvider.notifier).goBack();
    if (handled) {
      _searchController.clear();
      setState(() {});
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  void _clearSearchAndRun(VoidCallback action) {
    _searchController.clear();
    action();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final c = context.evColors;
    final view = ref.watch(addVehicleControllerProvider);
    final effectiveState = widget.debugStateOverride ?? view.dataState;
    final canPopRoute = view.step == AddVehicleStep.make;

    final searchHint = switch (view.step) {
      AddVehicleStep.make => l10n.addVehicleSearchMakeHint,
      AddVehicleStep.model => l10n.addVehicleSearchModelHint,
      AddVehicleStep.variant => l10n.addVehicleSearchVariantHint,
      AddVehicleStep.confirm => '',
    };

    String categoryLabel(VehicleCategory cat) => switch (cat) {
          VehicleCategory.twoWheeler => l10n.addVehicleCategoryTwoWheeler,
          VehicleCategory.threeWheeler => l10n.addVehicleCategoryThreeWheeler,
          VehicleCategory.fourWheeler => l10n.addVehicleCategoryFourWheeler,
        };

    final showOptions = effectiveState == ScreenDataState.success ||
        effectiveState == ScreenDataState.partial;

    return PopScope(
      canPop: canPopRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              V2Space.screenMargin,
              V2Space.sm,
              V2Space.screenMargin,
              V2Space.cardPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Round back button + title + dev-only "Sample" chip
                Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.arrow_back_rounded,
                      backgroundColor: c.card,
                      semanticLabel:
                          MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: _handleBack,
                    ),
                    const SizedBox(width: V2Space.gap),
                    Expanded(
                      child: Text(
                        l10n.addVehicleTitle,
                        style: tt.displaySmall,
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
                if (view.isSampleData) ...[
                  const SizedBox(height: V2Space.sm),
                  SampleChip(tooltip: l10n.sampleDataTooltip),
                ],
                const SizedBox(height: V2Space.gap),
                VehicleWizardProgress(step: view.step),
                const SizedBox(height: V2Space.gap),
                if (view.step != AddVehicleStep.confirm) ...[
                  TextField(
                    controller: _searchController,
                    onChanged: (q) {
                      setState(() {});
                      ref
                          .read(addVehicleControllerProvider.notifier)
                          .setSearchQuery(q);
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: c.card,
                      hintText: searchHint,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: c.muted,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? AccessibleIconButton(
                              icon: Icons.close_rounded,
                              semanticLabel: l10n.homeClearSearchTooltip,
                              color: c.muted,
                              onPressed: () => _clearSearchAndRun(
                                () => ref
                                    .read(addVehicleControllerProvider.notifier)
                                    .setSearchQuery(''),
                              ),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(V2Radii.pill),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(V2Radii.pill),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(V2Radii.pill),
                        borderSide: BorderSide(color: c.accent, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: V2Space.gap),
                ],
                if (effectiveState != ScreenDataState.success) ...[
                  DataStateView(
                    state: effectiveState,
                    customMessage: view.notConfigured
                        ? l10n.homeNoApiConfigured
                        : (effectiveState == ScreenDataState.empty
                            ? l10n.addVehicleNoMatches
                            : null),
                    onRetry: () => ref
                        .read(addVehicleControllerProvider.notifier)
                        .loadCurrentStep(retrying: true),
                    onSearchManually: () => _clearSearchAndRun(
                      () => ref
                          .read(addVehicleControllerProvider.notifier)
                          .setSearchQuery(''),
                    ),
                  ),
                  if (showOptions) const SizedBox(height: V2Space.gap),
                ],
                if (showOptions)
                  Expanded(
                    child: switch (view.step) {
                      AddVehicleStep.make => ListView.builder(
                          itemCount: view.makes.length,
                          itemBuilder: (_, i) {
                            final make = view.makes[i];
                            return VehicleOptionTile(
                              title: make.name,
                              onTap: () => _clearSearchAndRun(
                                () => ref
                                    .read(addVehicleControllerProvider.notifier)
                                    .selectMake(make),
                              ),
                            );
                          },
                        ),
                      AddVehicleStep.model => ListView.builder(
                          itemCount: view.models.length,
                          itemBuilder: (_, i) {
                            final model = view.models[i];
                            return VehicleOptionTile(
                              title: model.name,
                              subtitle:
                                  '${model.makeName} · ${categoryLabel(model.category)}',
                              onTap: () => _clearSearchAndRun(
                                () => ref
                                    .read(addVehicleControllerProvider.notifier)
                                    .selectModel(model),
                              ),
                            );
                          },
                        ),
                      AddVehicleStep.variant => ListView.builder(
                          itemCount: view.variants.length,
                          itemBuilder: (_, i) {
                            final variant = view.variants[i];
                            return VehicleOptionTile(
                              title: variant.modelYear != null
                                  ? '${variant.name} (${variant.modelYear})'
                                  : variant.name,
                              subtitle: variant.connectorLabels.join(', '),
                              trailingBadge: InfoPill(
                                label: variant.isVerified
                                    ? l10n.addVehicleVerifiedBadge
                                    : l10n.unverifiedSpecBadge,
                                toneColor:
                                    variant.isVerified ? c.accent : c.warning,
                                backgroundColor: V2Effects.tonalTint(
                                  variant.isVerified ? c.accent : c.warning,
                                  c.raised,
                                  alpha: 0.14,
                                ),
                              ),
                              onTap: () => _clearSearchAndRun(
                                () => ref
                                    .read(addVehicleControllerProvider.notifier)
                                    .selectVariant(variant),
                              ),
                            );
                          },
                        ),
                      AddVehicleStep.confirm => SingleChildScrollView(
                          child: view.selectedVariant != null
                              ? VehicleConfirmPanel(
                                  variant: view.selectedVariant!,
                                  onConfirm: () {
                                    final saved = ref
                                        .read(addVehicleControllerProvider
                                            .notifier)
                                        .confirmSelection();
                                    if (saved == null) return;
                                    ref
                                        .read(garageControllerProvider.notifier)
                                        .addConfirmedVariant(saved);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.addVehicleSavedNotice(
                                            saved.displayLabel,
                                          ),
                                        ),
                                      ),
                                    );
                                    if (widget.onVehicleConfirmed != null) {
                                      widget.onVehicleConfirmed!(saved);
                                    } else if (context.canPop()) {
                                      context.pop();
                                    } else {
                                      context.go('/home');
                                    }
                                  },
                                )
                              : const SizedBox.shrink(),
                        ),
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
