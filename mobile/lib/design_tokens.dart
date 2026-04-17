import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for the editorial nocturne / glassmorphism redesign.
///
/// Keep this file pure: colors, radii, type scale. No widgets, no logic.
/// If a value shows up in more than one screen, it belongs here.

// -----------------------------------------------------------------------------
// Canvas & text
// -----------------------------------------------------------------------------

/// Ink black with a blue undertone. The whole app lives on this.
const Color kBg = Color(0xFF0A0B14);

/// Near-white, warm. Avoid pure #FFFFFF — it reads harsh on OLED.
const Color kTextPrimary = Color(0xFFF5F5F7);

/// Muted grey-lavender for captions, labels, helper text.
const Color kTextSecondary = Color(0xFFA8A8B3);

// -----------------------------------------------------------------------------
// Glass
// -----------------------------------------------------------------------------

/// Fill of any frosted panel. Kept deliberately low alpha (7%) so the aurora
/// beneath remains visible; glass should refract, not conceal.
final Color kGlassFill = Colors.white.withOpacity(0.07);

/// Hairline border. 18% alpha reads as a 0.5px bright edge at dark-mode
/// luminance — the defining detail of expensive glass.
final Color kGlassBorder = Colors.white.withOpacity(0.18);

/// Top-left sheen overlay — the "wet" highlight that suggests a curved
/// refractive surface. Overlaid as a LinearGradient in GlassCard.
final Color kGlassSheen = Colors.white.withOpacity(0.12);

// -----------------------------------------------------------------------------
// Aurora palette
// -----------------------------------------------------------------------------

/// Rose — the emotional warmth in the mesh.
const Color kAuroraRose = Color(0xFFFF6B9D);

/// Iris — primary brand-ish hue; used for focus glows and button gradients.
const Color kAuroraIris = Color(0xFF7A5FFF);

/// Cyan — the cool note. Balances the rose.
const Color kAuroraCyan = Color(0xFF00D4FF);

/// Amber — the "warm note". Used sparingly; one accent, not a theme color.
const Color kAuroraAmber = Color(0xFFFFB86B);

// -----------------------------------------------------------------------------
// Radii
// -----------------------------------------------------------------------------

const double kRadiusCard = 28;
const double kRadiusField = 16;
const double kRadiusPill = 100;

// -----------------------------------------------------------------------------
// Typography
// -----------------------------------------------------------------------------

/// Display — Instrument Serif italic. Reserved for headlines and "moments".
/// Never body copy. The italic axis is the editorial signature.
TextStyle get kDisplayStyle => GoogleFonts.instrumentSerif(
      fontStyle: FontStyle.italic,
      fontSize: 52,
      height: 1.02,
      letterSpacing: -0.5,
      color: kTextPrimary,
      fontWeight: FontWeight.w400,
    );

/// Body — Manrope 400. The workhorse.
TextStyle get kBodyStyle => GoogleFonts.manrope(
      fontSize: 15,
      height: 1.45,
      letterSpacing: 0.1,
      color: kTextPrimary,
      fontWeight: FontWeight.w400,
    );

/// Label — Manrope 500, slightly tracked, slightly smaller. Used on form
/// fields, captions, button text (with 600 override).
TextStyle get kLabelStyle => GoogleFonts.manrope(
      fontSize: 13,
      height: 1.3,
      letterSpacing: 0.2,
      color: kTextSecondary,
      fontWeight: FontWeight.w500,
    );
