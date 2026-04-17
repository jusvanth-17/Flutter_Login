import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'api_client.dart';
import 'auth_service.dart';
import 'design_tokens.dart';
import 'home_screen.dart';
import 'widgets/aurora_background.dart';
import 'widgets/glass_button.dart';
import 'widgets/glass_card.dart';
import 'widgets/glass_text_field.dart';

/// Combined login + register screen.
/// Uses `setState` only (no Provider/Riverpod/BLoC) per project choice.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum _Mode { login, register }

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  _Mode _mode = _Mode.login;
  // Kept mutable: the `_submit()` TODO below will flip this during async work.
  // ignore: prefer_final_fields
  bool _busy = false;
  String? _errorText;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  /// TODO (DECISION #4 — you write this):
  ///   Form submission UX has real trade-offs. Implement `_submit()` below.
  ///
  ///   Must do these things in *some* order:
  ///     1. Validate the form (`_formKey.currentState!.validate()`).
  ///     2. Set `_busy = true`, clear `_errorText`, trigger setState.
  ///     3. Call `ApiClient.register(...)` OR `ApiClient.login(...)` depending
  ///        on `_mode`.
  ///     4. On register-success, you have TWO choices (this is the decision):
  ///        Option A — auto-login: call ApiClient.login next, store the token,
  ///          then navigate to HomeScreen. Slick UX, fewer steps.
  ///        Option B — switch to login mode and show a success message.
  ///          Explicit, but user taps "login" again.
  ///     5. On login-success, store the token via `AuthService.instance
  ///        .setToken(...)` and `Navigator.pushReplacement` to HomeScreen.
  ///     6. On any `ApiException`, put its `.message` into `_errorText` so
  ///        the red banner below shows it.
  ///     7. In `finally`, set `_busy = false` (but guard with `mounted`!).
  ///
  ///   The `mounted` guard matters: if the widget is disposed while an async
  ///   call is in-flight, calling setState throws.
  ///
  ///   Expected size: ~15–25 lines. Replace the stub below.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _busy = true;
      _errorText = null;
    });

    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    try {
      if (_mode == _Mode.register) {
        // Register, then auto-login for a seamless UX.
        await ApiClient.register(name: _nameCtrl.text.trim(), email: email, password: password);
        final loginResult = await ApiClient.login(email: email, password: password);
        await AuthService.instance.setToken(loginResult['token'] as String);
      } else {
        final result = await ApiClient.login(email: email, password: password);
        await AuthService.instance.setToken(result['token'] as String);
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorText = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorText = 'Connection failed. Is the server running?');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // Silence the "unused import" analyzer when the stub above is the only
  // reference path. These imports are used by the TODO guidance and by
  // the eventual implementation; keep them live.
  // ignore: unused_element
  void _keepReferences() {
    ApiClient.login;
    AuthService.instance;
    const HomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    final isLogin = _mode == _Mode.login;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: AuroraBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24 +
                      MediaQuery.of(context).viewInsets.bottom * 0.15,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 24),
                          _Headline(isLogin: isLogin),
                          const SizedBox(height: 32),
                          _StaggeredEntry(
                            delay: const Duration(milliseconds: 120),
                            child: GlassCard(
                              padding: const EdgeInsets.fromLTRB(
                                26,
                                28,
                                26,
                                24,
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Name field — only visible during registration.
                                    AnimatedSize(
                                      duration: const Duration(milliseconds: 280),
                                      curve: Curves.easeOutCubic,
                                      child: !isLogin
                                          ? Padding(
                                              padding: const EdgeInsets.only(bottom: 14),
                                              child: GlassTextField(
                                                controller: _nameCtrl,
                                                label: 'Full name',
                                                keyboardType: TextInputType.name,
                                                textInputAction: TextInputAction.next,
                                                validator: !isLogin
                                                    ? (v) {
                                                        if ((v?.trim() ?? '').isEmpty) {
                                                          return 'Name is required';
                                                        }
                                                        return null;
                                                      }
                                                    : null,
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                    GlassTextField(
                                      controller: _emailCtrl,
                                      label: 'Email',
                                      keyboardType:
                                          TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      autocorrect: false,
                                      validator: (v) {
                                        final s = v?.trim() ?? '';
                                        if (s.isEmpty) {
                                          return 'Email is required';
                                        }
                                        if (!s.contains('@')) {
                                          return 'Enter a valid email';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 14),
                                    GlassTextField(
                                      controller: _passwordCtrl,
                                      label: 'Password',
                                      obscureText: _obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) =>
                                          _busy ? null : _submit(),
                                      suffixIcon: IconButton(
                                        splashRadius: 20,
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          size: 20,
                                          color: kTextSecondary,
                                        ),
                                        onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                      ),
                                      validator: (v) {
                                        final s = v ?? '';
                                        if (s.isEmpty) {
                                          return 'Password is required';
                                        }
                                        // Keep client validation lenient —
                                        // the server is the source of truth
                                        // on password policy.
                                        if (s.length < 8) {
                                          return 'Must be at least 8 characters';
                                        }
                                        return null;
                                      },
                                    ),
                                    AnimatedSize(
                                      duration:
                                          const Duration(milliseconds: 240),
                                      curve: Curves.easeOutCubic,
                                      child: _errorText == null
                                          ? const SizedBox(height: 20)
                                          : Padding(
                                              padding: const EdgeInsets
                                                  .fromLTRB(0, 18, 0, 6),
                                              child: _ErrorPill(
                                                message: _errorText!,
                                              ),
                                            ),
                                    ),
                                    GlassButton(
                                      label: isLogin ? 'Log in' : 'Register',
                                      loading: _busy,
                                      onPressed: _busy ? null : _submit,
                                    ),
                                    const SizedBox(height: 8),
                                    _ModeSwitch(
                                      isLogin: isLogin,
                                      disabled: _busy,
                                      onTap: () => setState(() {
                                        _mode = isLogin
                                            ? _Mode.register
                                            : _Mode.login;
                                        _errorText = null;
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          _StaggeredEntry(
                            delay: const Duration(milliseconds: 260),
                            child: Center(
                              child: Text(
                                'by invitation · v1',
                                style: kLabelStyle.copyWith(
                                  fontSize: 11,
                                  letterSpacing: 2.4,
                                  color: kTextSecondary.withOpacity(0.55),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The editorial display headline. Swaps "Welcome back." / "Begin." with a
/// cross-fade so the mode change feels deliberate, not jarring.
class _Headline extends StatelessWidget {
  const _Headline({required this.isLogin});
  final bool isLogin;

  @override
  Widget build(BuildContext context) {
    final word = isLogin ? 'Welcome back.' : 'Begin.';
    final caption = isLogin
        ? 'Sign in to pick up where you left off.'
        : 'Create an account. One minute, maybe less.';

    return _StaggeredEntry(
      delay: const Duration(milliseconds: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.08),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                      parent: anim, curve: Curves.easeOutCubic),
                ),
                child: child,
              ),
            ),
            child: Text(
              word,
              key: ValueKey(word),
              style: kDisplayStyle.copyWith(fontSize: 56),
            ),
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: Text(
              caption,
              key: ValueKey(caption),
              style: kBodyStyle.copyWith(
                color: kTextSecondary,
                fontSize: 14.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rose-tinted glass pill for auth errors. Replaces the Material red banner.
class _ErrorPill extends StatelessWidget {
  const _ErrorPill({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: kAuroraRose.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: kAuroraRose.withOpacity(0.45),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 16,
            color: kAuroraRose.withOpacity(0.9),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.manrope(
                fontSize: 13,
                height: 1.35,
                color: kTextPrimary.withOpacity(0.92),
                letterSpacing: 0.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "No account? Register" / "Already have an account? Log in".
/// The prompt half is secondary; the verb is primary with a hairline
/// underline — reads as a link without shouting.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({
    required this.isLogin,
    required this.disabled,
    required this.onTap,
  });
  final bool isLogin;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final prompt = isLogin ? 'No account?' : 'Already have an account?';
    final verb = isLogin ? 'Register' : 'Log in';

    return TextButton(
      onPressed: disabled ? null : onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 10),
        overlayColor: Colors.white.withOpacity(0.04),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: RichText(
        text: TextSpan(
          style: GoogleFonts.manrope(
            fontSize: 13.5,
            color: kTextSecondary,
            letterSpacing: 0.2,
          ),
          children: [
            TextSpan(text: '$prompt  '),
            TextSpan(
              text: verb,
              style: GoogleFonts.manrope(
                fontSize: 13.5,
                color: kTextPrimary,
                letterSpacing: 0.2,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: kTextPrimary.withOpacity(0.5),
                decorationThickness: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Staggered fade+slide entry. Drop into any widget tree and it'll animate
/// in once after [delay]. Used to cascade the headline → card → footer on
/// first mount.
class _StaggeredEntry extends StatelessWidget {
  const _StaggeredEntry({required this.child, required this.delay});
  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 720),
      curve: Curves.easeOutCubic,
      builder: (context, t, ch) {
        // Gate the animation until `delay` elapses by mapping t through a
        // piecewise function: stay at 0 until delay fraction, then ease.
        final totalMs = 720 + delay.inMilliseconds;
        final start = delay.inMilliseconds / totalMs;
        final effective = t < start ? 0.0 : (t - start) / (1 - start);
        final eased = Curves.easeOutCubic.transform(effective);
        return Opacity(
          opacity: eased,
          child: Transform.translate(
            offset: Offset(0, (1 - eased) * 14),
            child: ch,
          ),
        );
      },
      child: child,
    );
  }
}
