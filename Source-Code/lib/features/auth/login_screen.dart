import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/picora_logo.dart';
import '../../core/widgets/picora_motion.dart';

/// Professional blue-and-white login page with email & password fields,
/// show/hide password toggle, forgot password dialog, Remember Me, strict
/// input validation, clear inline error messages, and smooth transitions.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onSignIn,
    required this.onProviderSignIn,
    this.onCheckEmailExists,
    this.onOpenSignUp,
  });

  /// Returns an error message on failure, or `null` when login succeeds.
  final Future<String?> Function({
    required String email,
    required String password,
    required bool rememberMe,
  }) onSignIn;
  final Future<String?> Function({
    required String provider,
    required String name,
    required String email,
  }) onProviderSignIn;
  final bool Function(String email)? onCheckEmailExists;
  final VoidCallback? onOpenSignUp;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );
  static final _hasLetterRegex = RegExp(r'[A-Za-z]');
  static final _hasDigitRegex = RegExp(r'[0-9]');

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _submitting = false;
  bool _submittedOnce = false;
  String? _bannerError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (!_isSignUp) return null;
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return context.tr.errNameRequired;
    if (trimmed.length < 2) return context.tr.errNameShort;
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return context.tr.errEmailRequired;
    if (!_emailRegex.hasMatch(trimmed)) {
      return context.tr.errEmailInvalid;
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return context.tr.errPasswordRequired;
    if (raw.length < 8) return context.tr.errPasswordShort;
    if (_isSignUp &&
        (!_hasLetterRegex.hasMatch(raw) || !_hasDigitRegex.hasMatch(raw))) {
      return context.tr.errPasswordComplexity;
    }
    return null;
  }

  void _clearBannerError() {
    if (_bannerError != null) {
      setState(() => _bannerError = null);
    }
  }

  void _switchMode(bool signUp) {
    if (signUp && widget.onOpenSignUp != null) {
      widget.onOpenSignUp!();
      return;
    }
    if (_isSignUp == signUp) return;
    setState(() {
      _isSignUp = signUp;
      _submittedOnce = false;
      _bannerError = null;
    });
    _formKey.currentState?.reset();
  }

  void _fillDemoCredentials() {
    HapticFeedback.selectionClick();
    setState(() {
      _emailCtrl.text = 'elena@picora.app';
      _passwordCtrl.text = 'Picora2026';
      if (_isSignUp) _nameCtrl.text = 'Elena Vance';
      _bannerError = null;
    });
    if (_submittedOnce) _formKey.currentState?.validate();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submittedOnce = true);

    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      HapticFeedback.lightImpact();
      setState(() {
        _bannerError = context.tr.errFixFields;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _bannerError = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;

    final error = await widget.onSignIn(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      rememberMe: _rememberMe,
    );
    if (!mounted) return;

    setState(() {
      _submitting = false;
      if (error != null) {
        _bannerError = error;
      }
    });
    if (error != null) {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetFormKey = GlobalKey<FormState>();
    final resetCtrl = TextEditingController(text: _emailCtrl.text.trim());

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: ctx.accentSoftColor,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.lock_reset_rounded,
                color: ctx.accentColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(context.tr.forgotPasswordTitle)),
          ],
        ),
        content: Form(
          key: resetFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr.forgotPasswordBody,
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: resetCtrl,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: context.tr.emailAddress,
                  hintText: 'you@example.com',
                  prefixIcon: Icon(
                    Icons.mail_outline_rounded,
                    color: ctx.accentColor,
                    size: 20,
                  ),
                ),
                validator: _validateEmail,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.tr.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (!(resetFormKey.currentState?.validate() ?? false)) return;
              final target = resetCtrl.text.trim();
              final exists = widget.onCheckEmailExists?.call(target) ?? true;
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    exists
                        ? 'Reset link sent to $target'
                        : 'No account found for $target. Sign up first.',
                  ),
                ),
              );
            },
            child: Text(context.tr.sendResetLink),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    return Scaffold(
      backgroundColor: context.canvasColor,
      body: Stack(
        children: [
          // Soft sapphire ambient header glow
          Positioned(
            top: -120,
            left: -80,
            right: -80,
            height: 360,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.3),
                    radius: 0.95,
                    colors: [
                      context.isDark
                          ? AppColors.royalBlue.withValues(alpha: 0.30)
                          : const Color(0xFFD6E6FF),
                      context.canvasColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FadeSlideIn(
                        duration: const Duration(milliseconds: 420),
                        child: Column(
                          children: [
                            const PicoraLogo(size: 68),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              _isSignUp
                                  ? context.tr.createYourAccount
                                  : context.tr.welcomeBack,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.75,
                                color: context.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _isSignUp
                                  ? context.tr.signupSubtitle
                                  : context.tr.loginSubtitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      // Elevated porcelain white auth card
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 80),
                        duration: const Duration(milliseconds: 460),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.featureRadius),
                            border: Border.all(color: context.hairlineColor),
                            boxShadow: AppSpacing.cardShadow(context),
                          ),
                          child: Form(
                            key: _formKey,
                            autovalidateMode: _submittedOnce
                                ? AutovalidateMode.onUserInteraction
                                : AutovalidateMode.disabled,
                            child: AutofillGroup(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Log In / Sign Up pill toggle
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: context.surfaceMutedColor,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      children: [
                                        _AuthModeTab(
                                          label: context.tr.logIn,
                                          selected: !_isSignUp,
                                          onTap: () => _switchMode(false),
                                        ),
                                        _AuthModeTab(
                                          label: context.tr.signUp,
                                          selected: _isSignUp,
                                          onTap: () => _switchMode(true),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  // Animated inline error banner
                                  AnimatedSize(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    child: _bannerError == null
                                        ? const SizedBox.shrink()
                                        : Container(
                                            margin: const EdgeInsets.only(
                                              bottom: AppSpacing.md,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: errorColor
                                                  .withValues(alpha: 0.08),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: errorColor
                                                    .withValues(alpha: 0.32),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.error_outline_rounded,
                                                  size: 18,
                                                  color: errorColor,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    _bannerError!,
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight: FontWeight.w500,
                                                      color: errorColor,
                                                    ),
                                                  ),
                                                ),
                                                GestureDetector(
                                                  onTap: _clearBannerError,
                                                  child: Icon(
                                                    Icons.close_rounded,
                                                    size: 16,
                                                    color: errorColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                  // Optional full name field on Sign Up
                                  AnimatedSize(
                                    duration: const Duration(milliseconds: 240),
                                    curve: Curves.easeOutCubic,
                                    child: _isSignUp
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: AppSpacing.sm,
                                            ),
                                            child: TextFormField(
                                              controller: _nameCtrl,
                                              textCapitalization:
                                                  TextCapitalization.words,
                                              textInputAction:
                                                  TextInputAction.next,
                                              autofillHints: const [
                                                AutofillHints.name,
                                              ],
                                              onChanged: (_) =>
                                                  _clearBannerError(),
                                              decoration: InputDecoration(
                                                labelText: 'Full name',
                                                hintText: 'Elena Vance',
                                                prefixIcon: Icon(
                                                  Icons.person_outline_rounded,
                                                  color: context.accentColor,
                                                  size: 20,
                                                ),
                                              ),
                                              validator: _validateName,
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  // Email field
                                  TextFormField(
                                    controller: _emailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autocorrect: false,
                                    autofillHints: const [AutofillHints.email],
                                    onChanged: (_) => _clearBannerError(),
                                    decoration: InputDecoration(
                                      labelText: context.tr.emailAddress,
                                      hintText: 'you@example.com',
                                      prefixIcon: Icon(
                                        Icons.mail_outline_rounded,
                                        color: context.accentColor,
                                        size: 20,
                                      ),
                                    ),
                                    validator: _validateEmail,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  // Password field with show/hide toggle
                                  TextFormField(
                                    controller: _passwordCtrl,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: [
                                      _isSignUp
                                          ? AutofillHints.newPassword
                                          : AutofillHints.password,
                                    ],
                                    onChanged: (_) => _clearBannerError(),
                                    onFieldSubmitted: (_) => _submit(),
                                    decoration: InputDecoration(
                                      labelText: context.tr.password,
                                      hintText: _isSignUp
                                          ? '8+ chars with letters & numbers'
                                          : 'Enter your password',
                                      prefixIcon: Icon(
                                        Icons.lock_outline_rounded,
                                        color: context.accentColor,
                                        size: 20,
                                      ),
                                      suffixIcon: IconButton(
                                        tooltip: _obscurePassword
                                            ? 'Show password'
                                            : 'Hide password',
                                        icon: AnimatedSwitcher(
                                          duration:
                                              const Duration(milliseconds: 180),
                                          child: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            key: ValueKey(_obscurePassword),
                                            color: context.inkMuted,
                                            size: 20,
                                          ),
                                        ),
                                        onPressed: () => setState(
                                          () =>
                                              _obscurePassword = !_obscurePassword,
                                        ),
                                      ),
                                    ),
                                    validator: _validatePassword,
                                  ),
                                  const SizedBox(height: 6),
                                  // Remember me + Forgot password row
                                  SizedBox(
                                    width: double.infinity,
                                    child: Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 2,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: Checkbox(
                                                value: _rememberMe,
                                                onChanged: (v) => setState(
                                                  () =>
                                                      _rememberMe = v ?? true,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: GestureDetector(
                                                onTap: () => setState(
                                                  () => _rememberMe =
                                                      !_rememberMe,
                                                ),
                                                child: Text(
                                                  context.tr.rememberMe,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: context
                                                            .inkSecondary,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (!_isSignUp)
                                          TextButton(
                                            onPressed:
                                                _showForgotPasswordDialog,
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 4,
                                              ),
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            child: Text(
                                              context.tr.forgotPassword,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  // Primary Login button
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: AppColors.brandGradient,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.pillRadius,
                                      ),
                                      boxShadow:
                                          AppSpacing.accentGlow(alpha: 0.30),
                                    ),
                                    child: FilledButton(
                                      onPressed: _submitting ? null : _submit,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        disabledBackgroundColor:
                                            Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 15,
                                        ),
                                      ),
                                      child: AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        child: _submitting
                                            ? const PicoraLoadingPulse(
                                                key: ValueKey('loading'),
                                                color: Colors.white,
                                                dotSize: 6.5,
                                              )
                                            : Text(
                                                _isSignUp
                                                    ? context.tr.createAccountBtn
                                                    : context.tr.logIn,
                                                key: ValueKey(_isSignUp),
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  // Convenience demo autofill chip
                                  Center(
                                    child: TextButton.icon(
                                      onPressed: _fillDemoCredentials,
                                      icon: const Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 15,
                                      ),
                                      label: Text(
                                        context.tr.fillDemoAccount,
                                        style: const TextStyle(fontSize: 12.5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Row(
                                    children: [
                                      const Expanded(child: Divider()),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm,
                                        ),
                                        child: Text(
                                          context.tr.orContinueWith,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.0,
                                            color: context.inkMuted,
                                          ),
                                        ),
                                      ),
                                      const Expanded(child: Divider()),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () async {
                                            final err =
                                                await widget.onProviderSignIn(
                                              provider: 'google',
                                              name: 'Elena Vance',
                                              email: 'elena@picora.app',
                                            );
                                            if (err != null && mounted) {
                                              setState(() => _bannerError = err);
                                            }
                                          },
                                          icon: const Icon(
                                            Icons.g_mobiledata_rounded,
                                            size: 22,
                                          ),
                                          label: const Text('Google'),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () async {
                                            final err =
                                                await widget.onProviderSignIn(
                                              provider: 'apple',
                                              name: 'Elena Vance',
                                              email: 'elena@picora.app',
                                            );
                                            if (err != null && mounted) {
                                              setState(() => _bannerError = err);
                                            }
                                          },
                                          icon: const Icon(
                                            Icons.apple_rounded,
                                            size: 20,
                                          ),
                                          label: const Text('Apple'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 160),
                        child: widget.onOpenSignUp == null
                            ? Text(
                                'Private, offline-first gallery · Sync stays on your device',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: context.inkMuted,
                                    ),
                              )
                            : Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    context.tr.dontHaveAccount,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  TextButton(
                                    onPressed: widget.onOpenSignUp,
                                    child: Text(context.tr.signUp),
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
        ],
      ),
    );
  }
}

class _AuthModeTab extends StatelessWidget {
  const _AuthModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? context.surfaceColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected ? AppSpacing.cardShadow(context) : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? context.accentColor : context.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
