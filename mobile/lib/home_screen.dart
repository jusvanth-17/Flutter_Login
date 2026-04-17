import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'auth_service.dart';
import 'design_tokens.dart';
import 'login_screen.dart';
import 'widgets/aurora_background.dart';
import 'widgets/glass_button.dart';
import 'widgets/glass_card.dart';

/// Signed-in home. The "you're in" moment.
///
/// Deliberately sparse — the aurora carries the visual weight; the card
/// only confirms state and gives the user one escape hatch (log out).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final token = AuthService.instance.token;
    final truncated = token == null
        ? '(none)'
        : '${token.substring(0, token.length.clamp(0, 28))}…';

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: Text(
          'home',
          style: GoogleFonts.manrope(
            fontSize: 13,
            letterSpacing: 3.0,
            fontWeight: FontWeight.w500,
            color: kTextSecondary.withOpacity(0.7),
          ),
        ),
        centerTitle: true,
      ),
      body: AuroraBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GlassCard(
                  padding: const EdgeInsets.fromLTRB(30, 36, 30, 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "You're in.",
                        style: kDisplayStyle.copyWith(fontSize: 52),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Session active.',
                        style: kBodyStyle.copyWith(
                          color: kTextSecondary,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'TOKEN',
                        style: kLabelStyle.copyWith(
                          fontSize: 10.5,
                          letterSpacing: 2.4,
                          color: kTextSecondary.withOpacity(0.65),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _TokenPill(text: truncated),
                      const SizedBox(height: 32),
                      GlassButton(
                        label: 'Log out',
                        variant: GlassButtonVariant.outline,
                        icon: Icons.logout_rounded,
                        onPressed: () async {
                          await AuthService.instance.clear();
                          if (!context.mounted) return;
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A smaller glass pill that holds the truncated JWT in a mono face.
/// Mono fonts are the one place we use something other than Manrope/Instrument
/// — tokens need monospaced digits or they look like garbage.
class _TokenPill extends StatelessWidget {
  const _TokenPill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: kGlassBorder.withOpacity(0.7),
          width: 0.5,
        ),
      ),
      child: SelectableText(
        text,
        style: GoogleFonts.jetBrainsMono(
          fontSize: 12.5,
          height: 1.4,
          letterSpacing: 0.2,
          color: kTextPrimary.withOpacity(0.9),
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}
