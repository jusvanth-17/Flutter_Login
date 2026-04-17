import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../design_tokens.dart';

/// Visual variants for [GlassButton].
///
/// - [primary]: filled glass + iris→rose gradient. The "commit" CTA.
/// - [outline]: glass only, hairline border, no gradient. For secondary
///   actions where the primary should dominate (e.g. Log out).
enum GlassButtonVariant { primary, outline }

/// Pill-shaped, frosted, haptic-enabled button.
///
/// Press → scales to 0.97 and fires [HapticFeedback.selectionClick].
/// loading → swaps the label for a compact progress indicator, disables
/// onPressed so the tap can't re-enter.
class GlassButton extends StatefulWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.variant = GlassButtonVariant.primary,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final GlassButtonVariant variant;
  final IconData? icon;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  void _setPressed(bool v) {
    if (!mounted) return;
    if (_pressed != v) setState(() => _pressed = v);
  }

  void _handleTap() {
    if (!_enabled) return;
    HapticFeedback.selectionClick();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isPrimary = widget.variant == GlassButtonVariant.primary;
    final radius = BorderRadius.circular(kRadiusPill);

    return AnimatedScale(
      scale: _pressed && _enabled ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: _enabled ? 1.0 : 0.6,
        duration: const Duration(milliseconds: 160),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: _handleTap,
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  // Base frost.
                  color: Colors.white
                      .withOpacity(isPrimary ? 0.08 : 0.05),
                  border: Border.all(
                    color: isPrimary
                        ? Colors.white.withOpacity(0.22)
                        : kGlassBorder,
                    width: 0.5,
                  ),
                  // Primary variant carries a soft iris bloom.
                  boxShadow: isPrimary
                      ? [
                          BoxShadow(
                            color: kAuroraIris.withOpacity(0.28),
                            blurRadius: 28,
                            spreadRadius: -4,
                            offset: const Offset(0, 10),
                          ),
                        ]
                      : null,
                  // Gradient sits on top of the frost, at low alpha.
                  gradient: isPrimary
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            kAuroraIris.withOpacity(0.35),
                            kAuroraRose.withOpacity(0.28),
                          ],
                        )
                      : null,
                ),
                child: Stack(
                  children: [
                    // Top-edge sheen so the pill doesn't read as flat.
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: radius,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.center,
                              colors: [
                                Colors.white.withOpacity(0.18),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: widget.loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  kTextPrimary,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.icon != null) ...[
                                  Icon(
                                    widget.icon,
                                    size: 17,
                                    color: kTextPrimary.withOpacity(0.92),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Text(
                                  widget.label,
                                  style: GoogleFonts.manrope(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                    color: kTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
