import 'dart:ui';

import 'package:flutter/material.dart';

import '../design_tokens.dart';

/// The canonical 4-layer glass stack.
///
/// 1. ClipRRect    — defines the corner radius; clips backdrop sampling.
/// 2. BackdropFilter — frosts whatever is behind (the aurora).
/// 3. Fill + hairline border — the glass material itself.
/// 4. Sheen overlay — a top-left highlight gradient, the "wet" detail.
///
/// Every frosted surface in the app should go through this widget (or share
/// its structure) so the material reads consistently across screens.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(28),
    this.borderRadius = kRadiusCard,
    this.sigma = 30,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double sigma;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: Container(
          decoration: BoxDecoration(
            color: kGlassFill,
            borderRadius: radius,
            border: Border.all(
              color: kGlassBorder,
              width: 0.5,
            ),
            // A soft drop shadow. Glass lifts off the aurora very gently.
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 40,
                offset: const Offset(0, 24),
              ),
            ],
          ),
          // The sheen layer. A second Container stacks a top-left highlight
          // so the surface looks curved, not painted-flat.
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          kGlassSheen,
                          Colors.white.withOpacity(0.02),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.35, 0.7],
                      ),
                    ),
                  ),
                ),
              ),
              // Inner-edge highlight — a second hairline inside the outer
              // border, 1px in, at 4% alpha. Sells the "glass thickness".
              Positioned.fill(
                child: IgnorePointer(
                  child: Padding(
                    padding: const EdgeInsets.all(1),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(borderRadius - 1),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.04),
                          width: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: padding,
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
