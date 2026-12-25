import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/station_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_state.dart';
import '../application/discovery_controller.dart';
import 'widgets/station_filters_sheet.dart';

/// UI_V2 manual Search screen (GPS-denied fallback + deep filtering).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    super.key,
    this.debugStateOverride,
    this.onOpenStation,
  });

  /// Strictly passed from dev flavor wrapper; always null in release builds.
  final ScreenDataState? debugStateOverride;
  final ValueChanged<String>? onOpenStation;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(discoveryControllerProvider).query.searchText;
    _controller = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openStation(String stationId) {
    if (widget.onOpenStation != null) {
      widget.onOpenStation!(stationId);
    } else {
      context.push('/stations/$stationId');
    }
  }

  void _submitQuery(String value) {
    ref.read(recentSearchesProvider.notifier).addQuery(value);
    ref.read(discoveryControllerProvider.notifier).setSearchText(value);
  }

  void _openFilters() {
    final view = ref.read(discoveryControllerProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => StationFiltersSheet(
        initialFilters: view.query.filters,
        availableConnectors: view.result.availableConnectors,
        availableOperators: view.result.availableOperators,
        onApply: (next) =>
            ref.read(discoveryControllerProvider.notifier).applyFilters(next),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final view = ref.watch(discoveryControllerProvider);
    final hasVehicle =
        ref.watch(sessionProvider.select((s) => s.primaryVehicleLabel != null));
    final recent = ref.watch(recentSearchesProvider);
    final effectiveState = widget.debugStateOverride ?? view.dataState;
    final stations = view.result.stations;
    final showResults = effectiveState == ScreenDataState.success ||
        effectiveState == ScreenDataState.partial;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                V2Space.screenMargin,
                V2Space.sm,
                V2Space.screenMargin,
                V2Space.gap,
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
                            context.go('/home');
                          }
                        },
                      ),
                      const SizedBox(width: V2Space.gap),
                      Expanded(
                        child: Text(
                          l10n.searchScreenTitle,
                          style: tt.displaySmall,
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                  if (view.result.isSampleData) ...[
                    const SizedBox(height: V2Space.sm),
                    SampleChip(tooltip: l10n.sampleDataTooltip),
                  ],
                  const SizedBox(height: V2Space.gap),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          textInputAction: TextInputAction.search,
                          onSubmitted: _submitQuery,
                          onChanged: (v) {
                            setState(() {});
                            ref
                                .read(discoveryControllerProvider.notifier)
                                .setSearchText(v);
                          },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: c.card,
                            hintText: l10n.homeSearchHint,
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: c.muted,
                            ),
                            suffixIcon: _controller.text.isNotEmpty
                                ? AccessibleIconButton(
                                    icon: Icons.close_rounded,
                                    semanticLabel: l10n.homeClearSearchTooltip,
                                    color: c.muted,
                                    onPressed: () {
                                      _controller.clear();
                                      setState(() {});
                                      ref
                                          .read(
                                            discoveryControllerProvider.notifier,
                                          )
                                          .setSearchText('');
                                    },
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
                              borderSide:
                                  BorderSide(color: c.accent, width: 1.5),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: V2Space.gap),
                      RoundIconButton(
                        icon: Icons.tune_rounded,
                        backgroundColor: c.card,
                        iconColor:
                            view.query.activeFilterCount > 0 ? c.accent : c.text,
                        badgeCount: view.query.activeFilterCount,
                        semanticLabel: view.query.activeFilterCount > 0
                            ? l10n.filterCountSemanticFormat(
                                l10n.actionFilters,
                                view.query.activeFilterCount,
                              )
                            : l10n.actionFilters,
                        onPressed: _openFilters,
                      ),
                    ],
                  ),
                  if (view.query.activeFilterCount > 0) ...[
                    const SizedBox(height: V2Space.sm),
                    SecondaryButton(
                      label: l10n.filtersClearAll,
                      onPressed: () => ref
                          .read(discoveryControllerProvider.notifier)
                          .clearFilters(),
                    ),
                  ],
                  if (recent.isNotEmpty && _controller.text.isEmpty) ...[
                    const SizedBox(height: V2Space.gap),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.searchRecentTitle,
                            style: tt.bodySmall,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              ref.read(recentSearchesProvider.notifier).clear(),
                          child: Text(l10n.searchClearRecent),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: V2Space.sm,
                      runSpacing: V2Space.xs,
                      children: [
                        for (final q in recent)
                          ActionChip(
                            label: Text(q),
                            onPressed: () {
                              _controller.text = q;
                              setState(() {});
                              _submitQuery(q);
                            },
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  V2Space.screenMargin,
                  0,
                  V2Space.screenMargin,
                  24,
                ),
                itemCount: showResults ? stations.length + 1 : 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    if (effectiveState == ScreenDataState.success) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: V2Space.gap),
                        child: Text(
                          l10n.searchResultsCount(stations.length),
                          style: withTabularFigures(tt.headlineSmall!),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: V2Space.gap),
                      child: DataStateView(
                        state: effectiveState,
                        customMessage: view.result.notConfigured
                            ? l10n.homeNoApiConfigured
                            : null,
                        onRetry: () => ref
                            .read(discoveryControllerProvider.notifier)
                            .load(retrying: true),
                        onSearchManually: () {
                          _controller.clear();
                          setState(() {});
                          ref
                              .read(discoveryControllerProvider.notifier)
                              .clearFilters();
                          ref
                              .read(discoveryControllerProvider.notifier)
                              .setSearchText('');
                        },
                      ),
                    );
                  }
                  final station = stations[index - 1];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: V2Space.gap),
                    child: StationCard(
                      key: ValueKey(station.id),
                      station: station,
                      showCompatibility: hasVehicle,
                      onTap: () => _openStation(station.id),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
