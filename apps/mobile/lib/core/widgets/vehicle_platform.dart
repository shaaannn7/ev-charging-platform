import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Generated unbranded studio renders with true RGBA transparent backgrounds.
/// Zero OEM logos, zero text, zero code-drawn vehicle silhouettes.
enum EvAsset {
  compact('assets/images/ev_compact.png'),
  scooter('assets/images/ev_scooter.png'),
  rickshaw('assets/images/ev_rickshaw.png'),
  charger('assets/images/ev_charger.png');

  const EvAsset(this.path);
  final String path;
}

/// Renders one of the bundled unbranded studio-lit PNG assets.
class EvRenderImage extends StatelessWidget {
  const EvRenderImage({
    super.key,
    required this.asset,
    required this.semanticLabel,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  final EvAsset asset;
  final String semanticLabel;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    return Image.asset(
      asset.path,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      errorBuilder: (_, __, ___) => SizedBox(
        width: width,
        height: height,
        child: Center(
          child: Icon(
            asset == EvAsset.charger
                ? Icons.ev_station_rounded
                : Icons.electric_car_rounded,
            size: 40,
            color: c.muted,
          ),
        ),
      ),
    );
  }
}

/// Vehicle or charger studio stage with the faint green ring platform under it
/// (matching UI_V2's mood reference). Does NOT draw vehicles in code.
class VehiclePlatformStage extends StatelessWidget {
  const VehiclePlatformStage({
    super.key,
    required this.asset,
    required this.semanticLabel,
    this.height = 196,
    this.showRing = true,
  });

  final EvAsset asset;
  final String semanticLabel;
  final double height;
  final bool showRing;

  @override
  Widget build(BuildContext context) {
    final accent = context.evColors.accent;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showRing)
            Positioned(
              left: 8,
              right: 8,
              bottom: height * 0.04,
              height: height * 0.34,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _PlatformRingPainter(accent: accent),
                ),
              ),
            ),
          Positioned.fill(
            bottom: showRing ? height * 0.11 : 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: EvRenderImage(
                asset: asset,
                semanticLabel: semanticLabel,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlatformRingPainter extends CustomPainter {
  const _PlatformRingPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.56);
    final outerRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.90,
      height: size.height * 0.78,
    );
    final innerRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.62,
      height: size.height * 0.50,
    );

    // Wide, soft elliptical ambient glow pool matching the ring geometry
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1.0, 0.36);
    final glowRadius = outerRect.width * 0.56;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: 0.14),
          accent.withValues(alpha: 0.05),
          accent.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: glowRadius));
    canvas.drawCircle(Offset.zero, glowRadius, glowPaint);
    canvas.restore();

    // Crisp faint outer ring
    final outerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..color = accent.withValues(alpha: 0.32);
    canvas.drawOval(outerRect, outerRing);

    // Subtle inner concentric ring
    final innerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = accent.withValues(alpha: 0.20);
    canvas.drawOval(innerRect, innerRing);
  }

  @override
  bool shouldRepaint(covariant _PlatformRingPainter oldDelegate) =>
      oldDelegate.accent != accent;
}
