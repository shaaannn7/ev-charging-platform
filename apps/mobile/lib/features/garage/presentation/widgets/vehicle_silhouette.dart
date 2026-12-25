import 'package:flutter/material.dart';

import '../../../../core/widgets/vehicle_platform.dart';
import '../../domain/vehicle_models.dart';

/// Maps each vehicle category to its generated unbranded transparent PNG render.
EvAsset evAssetForCategory(VehicleCategory category) => switch (category) {
      VehicleCategory.fourWheeler => EvAsset.compact,
      VehicleCategory.twoWheeler => EvAsset.scooter,
      VehicleCategory.threeWheeler => EvAsset.rickshaw,
    };

/// Renders the unbranded studio vehicle asset (no code-drawn vehicle art).
/// Optionally displays the faint green ring platform beneath it.
class VehicleSilhouette extends StatelessWidget {
  const VehicleSilhouette({
    super.key,
    required this.category,
    this.isPrimary = false,
    this.showPedestalRing = false,
    this.width = 96,
    this.height = 64,
    this.padding = EdgeInsets.zero,
  });

  final VehicleCategory category;
  final bool isPrimary;
  final bool showPedestalRing;
  final double width;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final semantic = switch (category) {
      VehicleCategory.fourWheeler => 'Compact electric vehicle',
      VehicleCategory.twoWheeler => 'Electric scooter',
      VehicleCategory.threeWheeler => 'Electric rickshaw',
    };
    if (showPedestalRing) {
      return Padding(
        padding: padding,
        child: VehiclePlatformStage(
          asset: evAssetForCategory(category),
          semanticLabel: semantic,
          height: height,
          showRing: true,
        ),
      );
    }
    return Padding(
      padding: padding,
      child: SizedBox(
        width: width,
        height: height,
        child: EvRenderImage(
          asset: evAssetForCategory(category),
          semanticLabel: semantic,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
