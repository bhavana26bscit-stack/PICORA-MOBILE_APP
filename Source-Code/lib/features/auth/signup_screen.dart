import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/picora_logo.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/models/auth_account.dart';

/// Dedicated blue-and-white account creation page featuring full name, email,
/// password (with live strength meter & visibility toggle), confirm password
/// (with independent visibility toggle & match validation), terms consent,
/// inline error banner, and a clear Account Created confirmation step.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    required this.onCreateAccount,
    required this.onEnterAccount,
    required this.onBackToLogin,
  });

  final Future<AuthResult> Function({
    required String name,
    required String email,
    required String password,
  }) onCreateAccount;
  final Future<void> Function(AuthAccount account) onEnterAccount;
  final VoidCallback onBackToLogin;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );
  static final _hasLetterRegex = RegExp(r'[A-Za-z]');
  static final _hasDigitRegex = RegExp(r'[0-9]');
  static final _hasSymbolRegex = RegExp(r'[^A-Za-z0-9\s]');

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _submittedOnce = false;
  bool _submitting = false;
  bool _accountCreated = false;
  AuthAccount? _createdAccount;
  String? _bannerError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return context.tr.errNameRequired;
    if (trimmed.length < 2) return context.tr.errNameShort;
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return context.tr.errEmailRequired;
    if (!_emailRegex.hasMatch(trimmed)) return context.tr.errEmailInvalid;
    return null;
  }

  String? _validatePassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return context.tr.errPasswordRequired;
    if (raw.length < 8) return context.tr.errPasswordShort;
    if (!_hasLetterRegex.hasMatch(raw) || !_hasDigitRegex.hasMatch(raw)) {
      return context.tr.errPasswordComplexity;
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return context.tr.errConfirmRequired;
    if (raw != _passwordCtrl.text) return context.tr.errPasswordsMismatch;
    return null;
  }

  _PasswordStrength _evaluateStrength(String password) {
    if (password.isEmpty) {
      return const _PasswordStrength(score: 0, label: '', color: AppColors.lightBorder);
    }
    int points = 0;
    if (password.length >= 8) points++;
    if (_hasLetterRegex.hasMatch(password)) points++;
    if (_hasDigitRegex.hasMatch(password)) points++;
    if (_hasSymbolRegex.hasMatch(password) || password.length >= 12) points++;

    return switch (points) {
      <= 1 => const _PasswordStrength(
          score: 0.25,
          label: 'Weak',
          color: AppColors.crimson,
        ),
      2 => const _PasswordStrength(
          score: 0.5,
          label: 'Fair',
          color: AppColors.amber,
        ),
      3 => const _PasswordStrength(
          score: 0.75,
          label: 'Strong',
          color: AppColors.skyAccent,
        ),
      _ => const _PasswordStrength(
          score: 1.0,
          label: 'Very strong',
          color: AppColors.royalBlue,
        ),
    };
  }

  void _clearErrors() {
    if (_bannerError != null) {
      setState(() => _bannerError = null);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submittedOnce = true;
      _showTermsError = !_acceptedTerms;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || !_acceptedTerms) {
      HapticFeedback.lightImpact();
      setState(() {
        _bannerError = !formValid
            ? 'Please review and fix the highlighted fields.'
            : 'Please accept the Terms & Privacy Policy to continue.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _bannerError = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;

    final result = await widget.onCreateAccount(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
    );
    if (!mounted) return;

    if (!result.isSuccess || result.account == null) {
      HapticFeedback.lightImpact();
      setState(() {
        _submitting = false;
        _bannerError = result.errorMessage ?? 'Could not create account.';
      });
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _submitting = false;
      _createdAccount = result.account;
      _accountCreated = true;
    });
  }

  Future<void> _enterApp() async {
    final account = _createdAccount;
    if (account != null) {
      await widget.onEnterAccount(account);
    }
  }

  void _showPolicySheet(String title) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xs,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Picora is an offline-first photo journal. Your frames, collections, notes, and profile details stay privately on this device. You can delete or reset your library at any time from Profile.',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Got it'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _initialsFromName(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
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
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.96, end: 1.0).animate(anim),
                        child: child,
                      ),
                    ),
                    child: _accountCreated
                        ? _buildSuccessCard(context)
                        : _buildFormView(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessCard(BuildContext context) {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    return Container(
      key: const ValueKey('signup_success'),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
        border: Border.all(color: context.hairlineColor),
        boxShadow: AppSpacing.cardShadow(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              shape: BoxShape.circle,
              boxShadow: AppSpacing.accentGlow(alpha: 0.32),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            context.tr.accountCreated,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: context.inkPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Welcome to Picora. Your private visual journal is ready to curate.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.surfaceMutedColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.hairlineColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    gradient: AppColors.brandGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      _initialsFromName(name),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: context.accentColor,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                boxShadow: AppSpacing.accentGlow(alpha: 0.30),
              ),
              child: FilledButton.icon(
                onPressed: _enterApp,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                label: Text(
                  context.tr.enterPicora,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormView(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    final password = _passwordCtrl.text;
    final strength = _evaluateStrength(password);

    return Column(
      key: const ValueKey('signup_form'),
      mainAxisSize: MainAxisSize.min,
      children: [
        // Top back row
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: widget.onBackToLogin,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: Text(context.tr.backToLogin),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        FadeSlideIn(
          duration: const Duration(milliseconds: 400),
          child: Column(
            children: [
              const PicoraLogo(size: 64),
              const SizedBox(height: AppSpacing.md),
              Text(
                context.tr.createYourAccount,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.75,
                  color: context.inkPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr.signupSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        // Step progress indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _StepDot(active: true, label: context.tr.stepDetails),
            Container(
              width: 28,
              height: 1.5,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              color: context.hairlineColor,
            ),
            _StepDot(active: false, label: context.tr.stepConfirm),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        // Elevated porcelain white card
        FadeSlideIn(
          delay: const Duration(milliseconds: 70),
          duration: const Duration(milliseconds: 450),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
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
                    // Dismissible inline error banner
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: _bannerError == null
                          ? const SizedBox.shrink()
                          : Container(
                              margin: const EdgeInsets.only(bottom: AppSpacing.md),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: errorColor.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: errorColor.withValues(alpha: 0.32),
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
                                    onTap: _clearErrors,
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
                    // Full Name
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      onChanged: (_) => _clearErrors(),
                      decoration: InputDecoration(
                        labelText: context.tr.fullName,
                        hintText: 'Elena Vance',
                        prefixIcon: Icon(
                          Icons.person_outline_rounded,
                          color: context.accentColor,
                          size: 20,
                        ),
                      ),
                      validator: _validateName,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // Email
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      autofillHints: const [AutofillHints.email],
                      onChanged: (_) => _clearErrors(),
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
                    // Password
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      onChanged: (_) => setState(() => _bannerError = null),
                      decoration: InputDecoration(
                        labelText: context.tr.password,
                        hintText: '8+ chars with letter & number',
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
                            duration: const Duration(milliseconds: 180),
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
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                      validator: _validatePassword,
                    ),
                    // Live password strength indicator
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: password.isEmpty
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          child: LinearProgressIndicator(
                                            value: strength.score,
                                            minHeight: 5,
                                            backgroundColor:
                                                context.surfaceMutedColor,
                                            valueColor: AlwaysStoppedAnimation(
                                              strength.color,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        strength.label,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: strength.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      _RulePill(
                                        met: password.length >= 8,
                                        label: '8+ chars',
                                      ),
                                      _RulePill(
                                        met: _hasLetterRegex.hasMatch(password),
                                        label: 'Letter',
                                      ),
                                      _RulePill(
                                        met: _hasDigitRegex.hasMatch(password),
                                        label: 'Number',
                                      ),
                                      _RulePill(
                                        met: _hasSymbolRegex.hasMatch(password),
                                        label: 'Symbol',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // Confirm Password
                    TextFormField(
                      controller: _confirmCtrl,
                      obscureText: _obscureConfirm,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      onChanged: (_) => _clearErrors(),
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: context.tr.confirmPassword,
                        hintText: 'Re-enter your password',
                        prefixIcon: Icon(
                          Icons.verified_user_outlined,
                          color: context.accentColor,
                          size: 20,
                        ),
                        suffixIcon: IconButton(
                          tooltip: _obscureConfirm
                              ? 'Show confirm password'
                              : 'Hide confirm password',
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              key: ValueKey(_obscureConfirm),
                              color: context.inkMuted,
                              size: 20,
                            ),
                          ),
                          onPressed: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                        ),
                      ),
                      validator: _validateConfirmPassword,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Terms consent row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _acceptedTerms,
                            isError: _showTermsError && !_acceptedTerms,
                            onChanged: (v) => setState(() {
                              _acceptedTerms = v ?? false;
                              if (_acceptedTerms) {
                                _showTermsError = false;
                                _bannerError = null;
                              }
                            }),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () => setState(() {
                                  _acceptedTerms = !_acceptedTerms;
                                  if (_acceptedTerms) _showTermsError = false;
                                }),
                                child: Text(
                                  'I agree to the ',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _showPolicySheet('Terms of Service'),
                                child: Text(
                                  'Terms of Service',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: context.accentColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              Text(
                                ' and ',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              GestureDetector(
                                onTap: () => _showPolicySheet('Privacy Policy'),
                                child: Text(
                                  'Privacy Policy',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: context.accentColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_showTermsError && !_acceptedTerms)
                      Padding(
                        padding: const EdgeInsets.only(left: 32, top: 4),
                        child: Text(
                          context.tr.errTermsRequired,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: errorColor,
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    // Primary Create Account CTA
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                        boxShadow: AppSpacing.accentGlow(alpha: 0.30),
                      ),
                      child: FilledButton(
                        onPressed: _submitting ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: _submitting
                              ? const PicoraLoadingPulse(
                                  key: ValueKey('loading'),
                                  color: Colors.white,
                                  dotSize: 6.5,
                                )
                              : Text(
                                  context.tr.createAccountBtn,
                                  key: const ValueKey('label'),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.tr.alreadyHaveAccount,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            TextButton(
              onPressed: widget.onBackToLogin,
              child: Text(context.tr.logIn),
            ),
          ],
        ),
      ],
    );
  }
}

class _PasswordStrength {
  const _PasswordStrength({
    required this.score,
    required this.label,
    required this.color,
  });

  final double score;
  final String label;
  final Color color;
}

class _RulePill extends StatelessWidget {
  const _RulePill({required this.met, required this.label});

  final bool met;
  final String label;

  @override
  Widget build(BuildContext context) {
    final bg = met ? context.accentSoftColor : context.surfaceMutedColor;
    final fg = met ? context.accentColor : context.inkMuted;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 12,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.active, required this.label});

  final bool active;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? context.accentColor : context.hairlineColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? context.accentColor : context.inkMuted,
          ),
        ),
      ],
    );
  }
}
