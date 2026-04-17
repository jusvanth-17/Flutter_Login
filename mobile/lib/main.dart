import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'auth_service.dart';
import 'design_tokens.dart';
import 'home_screen.dart';
import 'login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge: the aurora should paint behind the system chrome.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  await AuthService.instance.init();
  runApp(const LoginApp());
}

class LoginApp extends StatelessWidget {
  const LoginApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Start from Manrope for the whole text theme, then override the display
    // slots with Instrument Serif italic so any default Material widget that
    // reaches for `displayLarge` etc. still lands in-brand.
    final baseTextTheme = GoogleFonts.manropeTextTheme(
      ThemeData(brightness: Brightness.dark).textTheme,
    );

    final textTheme = baseTextTheme.copyWith(
      displayLarge: GoogleFonts.instrumentSerif(
        textStyle: baseTextTheme.displayLarge,
        fontStyle: FontStyle.italic,
        color: kTextPrimary,
      ),
      displayMedium: GoogleFonts.instrumentSerif(
        textStyle: baseTextTheme.displayMedium,
        fontStyle: FontStyle.italic,
        color: kTextPrimary,
      ),
      displaySmall: GoogleFonts.instrumentSerif(
        textStyle: baseTextTheme.displaySmall,
        fontStyle: FontStyle.italic,
        color: kTextPrimary,
      ),
      headlineLarge: GoogleFonts.instrumentSerif(
        textStyle: baseTextTheme.headlineLarge,
        fontStyle: FontStyle.italic,
        color: kTextPrimary,
      ),
    ).apply(
      bodyColor: kTextPrimary,
      displayColor: kTextPrimary,
    );

    return MaterialApp(
      title: 'Login App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.transparent,
        canvasColor: kBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kAuroraIris,
          brightness: Brightness.dark,
          surface: kBg,
        ),
        textTheme: textTheme,
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: kAuroraIris,
          selectionColor: Color(0x557A5FFF),
          selectionHandleColor: kAuroraIris,
        ),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
      ),
      home: AuthService.instance.isLoggedIn
          ? const HomeScreen()
          : const LoginScreen(),
    );
  }
}
