import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../design_tokens.dart';

/// A frosted text field that shares the app's glass vocabulary.
///
/// The focus state animates three things at once over 200ms:
///   - the border color fades from [kGlassBorder] to iris at 60%
///   - a soft iris bloom shadow fades in behind the field
///   - the label color warms toward [kTextPrimary]
///
/// Internally wraps a standard [TextFormField] so validators still work.
class GlassTextField extends StatefulWidget {
  const GlassTextField({
    super.key,
    required this.controller,
    required this.label,
    this.keyboardType,
    this.obscureText = false,
    this.textInputAction,
    this.onSubmitted,
    this.validator,
    this.suffixIcon,
    this.autocorrect = true,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final Widget? suffixIcon;
  final bool autocorrect;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_handleFocus);
  }

  void _handleFocus() {
    if (!mounted) return;
    final f = _focus.hasFocus;
    if (f != _focused) setState(() => _focused = f);
  }

  @override
  void dispose() {
    _focus.removeListener(_handleFocus);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(kRadiusField);
    final borderColor = _focused
        ? kAuroraIris.withOpacity(0.60)
        : kGlassBorder;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          // Focus bloom. Fades in via changing alpha on the same shadow.
          BoxShadow(
            color: kAuroraIris.withOpacity(_focused ? 0.15 : 0.0),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: radius,
              color: Colors.white.withOpacity(_focused ? 0.09 : 0.06),
              border: Border.all(color: borderColor, width: 0.5),
            ),
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focus,
              keyboardType: widget.keyboardType,
              obscureText: widget.obscureText,
              textInputAction: widget.textInputAction,
              onFieldSubmitted: widget.onSubmitted,
              validator: widget.validator,
              autocorrect: widget.autocorrect,
              cursorColor: kAuroraIris,
              cursorWidth: 1.4,
              style: kBodyStyle.copyWith(
                color: kTextPrimary,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                labelText: widget.label,
                labelStyle: kLabelStyle.copyWith(
                  color: _focused
                      ? kTextPrimary.withOpacity(0.92)
                      : kTextSecondary,
                ),
                floatingLabelStyle: GoogleFonts.manrope(
                  fontSize: 12,
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w500,
                  color: _focused
                      ? kAuroraIris.withOpacity(0.95)
                      : kTextSecondary,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                suffixIcon: widget.suffixIcon,
                errorStyle: GoogleFonts.manrope(
                  fontSize: 12,
                  color: kAuroraRose.withOpacity(0.9),
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
