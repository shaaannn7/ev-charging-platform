import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/widgets/state_views.dart';
import '../../features/auth/auth_state.dart';
import '../../l10n/app_localizations.dart';

/// DEV-FLAVOR ONLY overlay to preview all 9 ScreenDataState values on any Step 2 screen.
/// Never imported in release builds.
class DevStateSwitcherFrame extends ConsumerStatefulWidget {
  const DevStateSwitcherFrame({
    super.key,
    required this.builder,
    this.showVehicleToggle = false,
  });

  final Widget Function(BuildContext context, ScreenDataState? overrideState)
      builder;
  final bool showVehicleToggle;

  @override
  ConsumerState<DevStateSwitcherFrame> createState() =>
      _DevStateSwitcherFrameState();
}

class _DevStateSwitcherFrameState extends ConsumerState<DevStateSwitcherFrame> {
  ScreenDataState? _overrideState;

  void _openSheet() {
    final l10n = AppLocalizations.of(context)!;
    final hasVehicle = ref.read(sessionProvider).primaryVehicleLabel != null;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(V2Space.screenMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.devStateSwitcherTitle,
                style: Theme.of(ctx).textTheme.headlineSmall,
              ),
              const SizedBox(height: V2Space.gap),
              Wrap(
                spacing: V2Space.sm,
                runSpacing: V2Space.sm,
                children: [
                  ChoiceChip(
                    label: Text(l10n.devResetStateLabel),
                    selected: _overrideState == null,
                    onSelected: (_) {
                      setState(() => _overrideState = null);
                      Navigator.of(ctx).pop();
                    },
                  ),
                  for (final s in ScreenDataState.values)
                    ChoiceChip(
                      label: Text(s.name),
                      selected: _overrideState == s,
                      onSelected: (_) {
                        setState(() => _overrideState = s);
                        Navigator.of(ctx).pop();
                      },
                    ),
                ],
              ),
              if (widget.showVehicleToggle) ...[
                const SizedBox(height: V2Space.gap),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.devToggleVehicleLabel),
                  value: hasVehicle,
                  onChanged: (enabled) {
                    if (enabled) {
                      ref.read(sessionProvider.notifier).setPrimaryVehicle(
                            l10n.gallerySampleVehicleLabel,
                            vehicleId: 'dev-veh-1',
                            isUnverified: true,
                          );
                    } else {
                      ref.read(sessionProvider.notifier).clearPrimaryVehicle();
                    }
                    Navigator.of(ctx).pop();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Stack(
      children: [
        widget.builder(context, _overrideState),
        Positioned(
          right: V2Space.sm,
          bottom: MediaQuery.sizeOf(context).height * 0.42,
          child: FloatingActionButton.small(
            heroTag: 'dev-state-switcher-${widget.hashCode}',
            tooltip: l10n.devStateSwitcherTooltip,
            onPressed: _openSheet,
            child: const Icon(Icons.science_outlined, size: 18),
          ),
        ),
      ],
    );
  }
}
