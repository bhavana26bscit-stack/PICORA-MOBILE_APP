import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/models/user_profile.dart';
import '../../data/services/media_import_service.dart';
import '../../state/picora_controller.dart';

class _LanguageOption {
  const _LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.region,
  });

  final String code;
  final String name;
  final String nativeName;
  final String region;
}

const List<_LanguageOption> _kLanguages = [
  _LanguageOption(
    code: 'en',
    name: 'English',
    nativeName: 'English',
    region: 'United States',
  ),
  _LanguageOption(
    code: 'es',
    name: 'Spanish',
    nativeName: 'Español',
    region: 'España',
  ),
  _LanguageOption(
    code: 'fr',
    name: 'French',
    nativeName: 'Français',
    region: 'France',
  ),
  _LanguageOption(
    code: 'de',
    name: 'German',
    nativeName: 'Deutsch',
    region: 'Deutschland',
  ),
  _LanguageOption(
    code: 'it',
    name: 'Italian',
    nativeName: 'Italiano',
    region: 'Italia',
  ),
  _LanguageOption(
    code: 'pt',
    name: 'Portuguese',
    nativeName: 'Português',
    region: 'Portugal',
  ),
  _LanguageOption(
    code: 'ja',
    name: 'Japanese',
    nativeName: '日本語',
    region: '日本',
  ),
  _LanguageOption(
    code: 'ko',
    name: 'Korean',
    nativeName: '한국어',
    region: '대한민국',
  ),
  _LanguageOption(
    code: 'hi',
    name: 'Hindi',
    nativeName: 'हिन्दी',
    region: 'भारत',
  ),
  _LanguageOption(
    code: 'ar',
    name: 'Arabic',
    nativeName: 'العربية',
    region: 'العالم العربي',
  ),
];

_LanguageOption _languageByCode(String code) => _kLanguages.firstWhere(
      (l) => l.code == code,
      orElse: () => _kLanguages.first,
    );

/// Executive blue-and-white Profile page combining hero identity card, interactive
/// Saved Places stats, structured Personal Information card, validated Profile
/// Editing, Account Settings (including Change Password), Language Preferences,
/// Appearance toggle, and confirmed Log Out flow.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.onOpenSaved,
  });

  final VoidCallback? onOpenSaved;

  Future<void> _showAvatarPickerSheet(
    BuildContext context,
    PicoraController ctrl,
  ) async {
    final importer = MediaImportService();
    final hasCustomPhoto =
        ctrl.profile.avatarBase64 != null && ctrl.profile.avatarBase64!.isNotEmpty;

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profile Photo',
                style: AppTypography.editorialHeadline(ctx.inkPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose a portrait from your device or take a fresh shot.',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const _SheetIcon(icon: Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final result =
                      await importer.pickImage(source: ImageSource.gallery);
                  if (result == null) return;
                  ctrl.updateProfile(
                    ctrl.profile.copyWith(avatarBase64: result.base64Data),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile photo updated')),
                    );
                  }
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const _SheetIcon(icon: Icons.camera_alt_outlined),
                title: const Text('Take a photo'),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final result =
                      await importer.pickImage(source: ImageSource.camera);
                  if (result == null) return;
                  ctrl.updateProfile(
                    ctrl.profile.copyWith(avatarBase64: result.base64Data),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile photo updated')),
                    );
                  }
                },
              ),
              if (hasCustomPhoto)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.crimson.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.crimson,
                      size: 19,
                    ),
                  ),
                  title: const Text(
                    'Remove current photo',
                    style: TextStyle(color: AppColors.crimson),
                  ),
                  onTap: () {
                    ctrl.updateProfile(ctrl.profile.copyWith(clearAvatar: true));
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Reverted to initials avatar'),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showEditProfileSheet(
    BuildContext context,
    PicoraController ctrl,
  ) async {
    final formKey = GlobalKey<FormState>();
    final p = ctrl.profile;
    final nameCtrl = TextEditingController(text: p.name);
    final handleCtrl = TextEditingController(text: p.handle);
    final phoneCtrl = TextEditingController(text: p.phone);
    final locCtrl = TextEditingController(text: p.location);
    final gearCtrl = TextEditingController(text: p.primaryCamera);
    final bioCtrl = TextEditingController(text: p.bio);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final inset = MediaQuery.viewInsetsOf(ctx).bottom;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            inset + AppSpacing.xl,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Profile',
                  style: AppTypography.editorialHeadline(ctx.inkPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Keep your personal details, bio, and camera kit up to date.',
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().length < 2) {
                      return 'Enter at least 2 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: handleCtrl,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: '@yourhandle',
                    prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
                  ),
                  validator: (v) {
                    final raw = (v ?? '').trim().replaceFirst('@', '');
                    if (raw.length < 3) {
                      return 'Username must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    hintText: '+1 555 0100',
                    prefixIcon: Icon(Icons.phone_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: locCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Base location',
                    prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: gearCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Primary camera',
                    prefixIcon: Icon(Icons.camera_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: bioCtrl,
                  maxLines: 3,
                  maxLength: 160,
                  decoration: const InputDecoration(
                    labelText: 'Bio',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                      boxShadow: AppSpacing.accentGlow(alpha: 0.25),
                    ),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        if (!(formKey.currentState?.validate() ?? false)) return;
                        final rawHandle = handleCtrl.text.trim();
                        final normalizedHandle = rawHandle.startsWith('@')
                            ? rawHandle
                            : '@$rawHandle';
                        ctrl.updateProfile(
                          p.copyWith(
                            name: nameCtrl.text.trim(),
                            handle: normalizedHandle,
                            phone: phoneCtrl.text.trim(),
                            location: locCtrl.text.trim(),
                            primaryCamera: gearCtrl.text.trim(),
                            bio: bioCtrl.text.trim(),
                          ),
                        );
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile updated')),
                        );
                      },
                      child: const Text('Save Changes'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showChangePasswordSheet(
    BuildContext context,
    PicoraController ctrl,
  ) async {
    final formKey = GlobalKey<FormState>();
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscureCurrent = true;
    bool obscureNew = true;
    String? inlineError;
    bool saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final inset = MediaQuery.viewInsetsOf(ctx).bottom;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xs,
              AppSpacing.xl,
              inset + AppSpacing.xl,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Change Password',
                    style: AppTypography.editorialHeadline(ctx.inkPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter your current password and choose a strong new one.',
                    style: Theme.of(ctx).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (inlineError != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.crimson.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.crimson.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.crimson,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              inlineError!,
                              style: const TextStyle(
                                color: AppColors.crimson,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  TextFormField(
                    controller: currentCtrl,
                    obscureText: obscureCurrent,
                    decoration: InputDecoration(
                      labelText: 'Current password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureCurrent
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 20,
                        ),
                        onPressed: () => setSheetState(
                          () => obscureCurrent = !obscureCurrent,
                        ),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Enter current password' : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: newCtrl,
                    obscureText: obscureNew,
                    decoration: InputDecoration(
                      labelText: 'New password',
                      prefixIcon: const Icon(Icons.lock_reset_rounded, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureNew
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 20,
                        ),
                        onPressed: () =>
                            setSheetState(() => obscureNew = !obscureNew),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.length < 8) {
                        return 'Use at least 8 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: confirmCtrl,
                    obscureText: obscureNew,
                    decoration: const InputDecoration(
                      labelText: 'Confirm new password',
                      prefixIcon: Icon(Icons.verified_user_outlined, size: 20),
                    ),
                    validator: (v) {
                      if (v != newCtrl.text) return 'Passwords do not match';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                      ),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: saving
                            ? null
                            : () async {
                                if (!(formKey.currentState?.validate() ?? false)) {
                                  return;
                                }
                                setSheetState(() {
                                  saving = true;
                                  inlineError = null;
                                });
                                final res = await ctrl.changePassword(
                                  currentPassword: currentCtrl.text,
                                  newPassword: newCtrl.text,
                                );
                                if (!ctx.mounted) return;
                                if (!res.isSuccess) {
                                  setSheetState(() {
                                    saving = false;
                                    inlineError = res.errorMessage;
                                  });
                                  return;
                                }
                                Navigator.of(ctx).pop();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Password updated securely'),
                                    ),
                                  );
                                }
                              },
                        child: Text(saving ? 'Updating…' : 'Update Password'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showLanguageSheet(
    BuildContext context,
    PicoraController ctrl,
  ) async {
    String query = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filtered = _kLanguages.where((lang) {
            if (query.trim().isEmpty) return true;
            final q = query.trim().toLowerCase();
            return lang.name.toLowerCase().contains(q) ||
                lang.nativeName.toLowerCase().contains(q) ||
                lang.region.toLowerCase().contains(q);
          }).toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.68,
            maxChildSize: 0.90,
            minChildSize: 0.45,
            builder: (ctx, scrollCtrl) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xs,
                    AppSpacing.xl,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Language',
                        style: AppTypography.editorialHeadline(ctx.inkPrimary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Choose your preferred display language for Picora.',
                        style: Theme.of(ctx).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        onChanged: (v) => setSheetState(() => query = v),
                        decoration: InputDecoration(
                          hintText: 'Search languages…',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: ctx.accentColor,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (c, i) => const SizedBox(height: 6),
                    itemBuilder: (ctx, index) {
                      final lang = filtered[index];
                      final selected = ctrl.languageCode == lang.code;
                      return Material(
                        color: selected
                            ? ctx.accentSoftColor
                            : ctx.surfaceMutedColor.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(14),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: selected
                                  ? ctx.accentColor.withValues(alpha: 0.45)
                                  : Colors.transparent,
                            ),
                          ),
                          leading: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: selected ? ctx.accentColor : ctx.surfaceColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: ctx.hairlineColor),
                            ),
                            child: Center(
                              child: Text(
                                lang.code.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: selected ? Colors.white : ctx.inkPrimary,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            lang.nativeName,
                            style: TextStyle(
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w600,
                              color: ctx.inkPrimary,
                            ),
                          ),
                          subtitle: Text('${lang.name} · ${lang.region}'),
                          trailing: selected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: ctx.accentColor,
                                )
                              : null,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ctrl.setLanguageCode(lang.code);
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Language set to ${lang.nativeName} (${lang.name})',
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmLogout(
    BuildContext context,
    PicoraController ctrl,
  ) async {
    final confirmed = await showDialog<bool>(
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
                color: AppColors.crimson.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: AppColors.crimson,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(child: Text('Log out of Picora?')),
          ],
        ),
        content: Text(
          'Your locally saved photos, edits, and collections stay safely on this device.',
          style: Theme.of(ctx).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.crimson,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      await ctrl.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final profile = ctrl.profile;
    final account = ctrl.currentAccount;
    final currentLang = _languageByCode(ctrl.languageCode);
    final quickLanguages = _kLanguages.where((l) => ['en', 'es', 'fr', 'ja'].contains(l.code)).toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: FadeSlideIn(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageGutter,
                  AppSpacing.lg,
                  AppSpacing.pageGutter,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ACCOUNT', style: AppTypography.eyebrow(context)),
                              const SizedBox(height: 4),
                              Text(
                                'Profile',
                                style: AppTypography.editorialDisplay(
                                  context.inkPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: AppSpacing.cardShadow(context),
                          ),
                          child: Material(
                            color: context.surfaceColor,
                            shape: CircleBorder(
                              side: BorderSide(color: context.hairlineColor),
                            ),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _showEditProfileSheet(context, ctrl),
                              child: SizedBox(
                                width: 42,
                                height: 42,
                                child: Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: context.accentColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Executive Hero Profile Card
                    Container(
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
                        border: Border.all(color: context.hairlineColor),
                        boxShadow: AppSpacing.cardShadow(context),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 118,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  height: 80,
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF1F63EB),
                                        Color(0xFF0E3AA8),
                                      ],
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        right: -24,
                                        top: -28,
                                        child: Container(
                                          width: 110,
                                          height: 110,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white.withValues(alpha: 0.08),
                                          ),
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.topRight,
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withValues(alpha: 0.20),
                                              borderRadius: BorderRadius.circular(
                                                AppSpacing.pillRadius,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.verified_rounded,
                                                  size: 12,
                                                  color: Colors.white,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  account != null
                                                      ? '${account.provider.toUpperCase()} ACTIVE'
                                                      : 'PRO MEMBER',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: 0.9,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  left: AppSpacing.lg,
                                  top: 34,
                                  child: GestureDetector(
                                    onTap: () =>
                                        _showAvatarPickerSheet(context, ctrl),
                                    child: Stack(
                                      children: [
                                        Container(
                                          width: 82,
                                          height: 82,
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            color: context.surfaceColor,
                                            shape: BoxShape.circle,
                                            boxShadow: AppSpacing.cardShadow(context),
                                          ),
                                          child: _ProfileAvatar(profile: profile),
                                        ),
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            width: 26,
                                            height: 26,
                                            decoration: BoxDecoration(
                                              color: context.accentColor,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: context.surfaceColor,
                                                width: 2,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.camera_alt_rounded,
                                              size: 13,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: AppSpacing.lg,
                                  bottom: 4,
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _showEditProfileSheet(context, ctrl),
                                    icon: const Icon(Icons.edit_outlined, size: 15),
                                    label: const Text('Edit Profile'),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      textStyle: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              6,
                              AppSpacing.lg,
                              AppSpacing.lg,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.name,
                                  style: AppTypography.editorialHeadline(
                                    context.inkPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  profile.handle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: context.accentColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                if (profile.bio.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    profile.bio,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: context.inkPrimary,
                                          height: 1.45,
                                        ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Interactive Stats Strip highlighting Saved Places count
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                        border: Border.all(color: context.hairlineColor),
                        boxShadow: AppSpacing.cardShadow(context),
                      ),
                      child: Row(
                        children: [
                          _StatCell(
                            label: 'Saved Places',
                            value: '${ctrl.favoritePhotos.length}',
                            highlight: true,
                            onTap: onOpenSaved,
                          ),
                          _Divider(),
                          _StatCell(
                            label: 'Photos',
                            value: '${ctrl.activePhotos.length}',
                          ),
                          _Divider(),
                          _StatCell(
                            label: 'Albums',
                            value: '${ctrl.albums.length}',
                          ),
                          _Divider(),
                          _StatCell(
                            label: 'Edited',
                            value: '${ctrl.editedPhotos.length}',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    // Personal Information Section
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Personal Information',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => _showEditProfileSheet(context, ctrl),
                          child: const Text('Edit'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                        border: Border.all(color: context.hairlineColor),
                        boxShadow: AppSpacing.cardShadow(context),
                      ),
                      child: Column(
                        children: [
                          _InfoRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Full Name',
                            value: profile.name,
                          ),
                          const Divider(height: 1),
                          _InfoRow(
                            icon: Icons.alternate_email_rounded,
                            label: 'Username',
                            value: profile.handle,
                          ),
                          if (account != null) ...[
                            const Divider(height: 1),
                            _InfoRow(
                              icon: Icons.mail_outline_rounded,
                              label: 'Email Address',
                              value: account.email,
                            ),
                          ],
                          if (profile.phone.isNotEmpty) ...[
                            const Divider(height: 1),
                            _InfoRow(
                              icon: Icons.phone_outlined,
                              label: 'Phone Number',
                              value: profile.phone,
                            ),
                          ],
                          if (profile.location.isNotEmpty) ...[
                            const Divider(height: 1),
                            _InfoRow(
                              icon: Icons.location_on_outlined,
                              label: 'Location',
                              value: profile.location,
                            ),
                          ],
                          if (profile.primaryCamera.isNotEmpty) ...[
                            const Divider(height: 1),
                            _InfoRow(
                              icon: Icons.camera_outlined,
                              label: 'Camera Kit',
                              value: profile.primaryCamera,
                            ),
                          ],
                          if (account != null) ...[
                            const Divider(height: 1),
                            _InfoRow(
                              icon: Icons.calendar_today_outlined,
                              label: 'Member Since',
                              value: Formatters.monthYear(account.createdAt),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    // Language Preferences Section
                    Text(
                      'Language Preferences',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                        border: Border.all(color: context.hairlineColor),
                        boxShadow: AppSpacing.cardShadow(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const _SheetIcon(icon: Icons.language_rounded),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      currentLang.nativeName,
                                      style: Theme.of(context).textTheme.titleSmall,
                                    ),
                                    Text(
                                      '${currentLang.name} · ${currentLang.region}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: context.accentSoftColor,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.pillRadius,
                                  ),
                                ),
                                child: Text(
                                  currentLang.code.toUpperCase(),
                                  style: TextStyle(
                                    color: context.accentColor,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ...quickLanguages.map((lang) {
                                final selected = ctrl.languageCode == lang.code;
                                return ChoiceChip(
                                  label: Text(lang.nativeName),
                                  selected: selected,
                                  showCheckmark: false,
                                  selectedColor: context.accentColor,
                                  backgroundColor: context.surfaceMutedColor,
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? Colors.white
                                        : context.inkPrimary,
                                  ),
                                  side: BorderSide(
                                    color: selected
                                        ? context.accentColor
                                        : context.hairlineColor,
                                  ),
                                  onSelected: (_) {
                                    HapticFeedback.selectionClick();
                                    ctrl.setLanguageCode(lang.code);
                                  },
                                );
                              }),
                              ActionChip(
                                avatar: Icon(
                                  Icons.more_horiz_rounded,
                                  size: 16,
                                  color: context.accentColor,
                                ),
                                label: const Text('All 10 languages'),
                                onPressed: () =>
                                    _showLanguageSheet(context, ctrl),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    // Appearance
                    Text(
                      'Appearance',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: context.surfaceMutedColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.hairlineColor),
                      ),
                      child: Row(
                        children: [
                          _ThemeOption(
                            icon: Icons.brightness_auto_outlined,
                            label: 'System',
                            selected: ctrl.themeMode == ThemeMode.system,
                            onTap: () => ctrl.setThemeMode(ThemeMode.system),
                          ),
                          _ThemeOption(
                            icon: Icons.light_mode_outlined,
                            label: 'Light',
                            selected: ctrl.themeMode == ThemeMode.light,
                            onTap: () => ctrl.setThemeMode(ThemeMode.light),
                          ),
                          _ThemeOption(
                            icon: Icons.dark_mode_outlined,
                            label: 'Dark',
                            selected: ctrl.themeMode == ThemeMode.dark,
                            onTap: () => ctrl.setThemeMode(ThemeMode.dark),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    // Account Settings Section
                    Text(
                      'Account Settings',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Material(
                      color: context.surfaceColor,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                        side: BorderSide(color: context.hairlineColor),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const _SheetIcon(
                              icon: Icons.lock_reset_rounded,
                            ),
                            title: const Text('Change password'),
                            subtitle: const Text(
                              'Protected locally with salted SHA-256 hash',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _showChangePasswordSheet(context, ctrl),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            value: ctrl.notificationsEnabled,
                            onChanged: ctrl.setNotificationsEnabled,
                            secondary: const _SheetIcon(
                              icon: Icons.notifications_none_rounded,
                            ),
                            title: const Text('Notifications'),
                            subtitle: const Text(
                              'Weekly curation recaps and backup alerts',
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            value: ctrl.compactGrid,
                            onChanged: ctrl.setCompactGrid,
                            secondary: const _SheetIcon(
                              icon: Icons.grid_on_rounded,
                            ),
                            title: const Text('Compact 3-column feed'),
                            subtitle: const Text(
                              'Show denser contact-sheet tiles on Home',
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            value: ctrl.autoSaveExif,
                            onChanged: ctrl.setAutoSaveExif,
                            secondary: const _SheetIcon(
                              icon: Icons.camera_enhance_outlined,
                            ),
                            title: const Text('Preserve EXIF metadata'),
                            subtitle: const Text(
                              'Keep lens, shutter, ISO, and location notes',
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            value: ctrl.wifiOnlyBackup,
                            onChanged: ctrl.setWifiOnlyBackup,
                            secondary: const _SheetIcon(icon: Icons.wifi_rounded),
                            title: const Text('Wi-Fi only sync'),
                            subtitle: const Text(
                              'Avoid mobile data when archiving high-res frames',
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const _SheetIcon(
                              icon: Icons.offline_pin_outlined,
                            ),
                            title: const Text('Offline-first archive'),
                            subtitle: const Text(
                              'All frames, edits, and notes stay on device',
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: context.accentSoftColor,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.pillRadius,
                                ),
                              ),
                              child: Text(
                                'ACTIVE',
                                style: TextStyle(
                                  color: context.accentColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    // Support & App Section
                    Text(
                      'App & Support',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Material(
                      color: context.surfaceColor,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                        side: BorderSide(color: context.hairlineColor),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const _SheetIcon(
                              icon: Icons.auto_awesome_outlined,
                            ),
                            title: const Text('Replay splash screen'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: ctrl.replaySplash,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const _SheetIcon(
                              icon: Icons.play_circle_outline_rounded,
                            ),
                            title: const Text('Replay introduction'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: ctrl.replayOnboarding,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const _SheetIcon(icon: Icons.restore_rounded),
                            title: const Text('Reset sample library'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              ctrl.resetDemoLibrary();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Restored default Picora library'),
                                ),
                              );
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const _SheetIcon(
                              icon: Icons.info_outline_rounded,
                            ),
                            title: const Text('About Picora'),
                            subtitle: Text('Version ${AppConstants.appVersion}'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => showAboutDialog(
                              context: context,
                              applicationName: AppConstants.appName,
                              applicationVersion: AppConstants.appVersion,
                              applicationLegalese: AppConstants.appTagline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Prominent Log Out button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmLogout(context, ctrl),
                        icon: const Icon(Icons.logout_rounded, size: 19),
                        label: const Text('Log Out'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.crimson,
                          backgroundColor:
                              AppColors.crimson.withValues(alpha: 0.06),
                          side: BorderSide(
                            color: AppColors.crimson.withValues(alpha: 0.30),
                            width: 1.2,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.bottomNavInset + 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: context.accentSoftColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: context.accentColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: context.inkMuted,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.inkPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatefulWidget {
  const _ProfileAvatar({required this.profile});

  final UserProfile profile;

  @override
  State<_ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<_ProfileAvatar> {
  Uint8List? _bytes;
  String? _cached;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile.avatarBase64 != widget.profile.avatarBase64) {
      _sync();
    }
  }

  void _sync() {
    final raw = widget.profile.avatarBase64;
    if (raw != null && raw.isNotEmpty && raw != _cached) {
      _cached = raw;
      try {
        _bytes = base64Decode(raw);
      } catch (_) {
        _bytes = null;
      }
    } else if (raw == null || raw.isEmpty) {
      _cached = null;
      _bytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_bytes != null) {
      return ClipOval(
        child: Image.memory(
          _bytes!,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      );
    }
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.brandGradient,
      ),
      child: Center(
        child: Text(
          widget.profile.initials,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _SheetIcon extends StatelessWidget {
  const _SheetIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: context.accentSoftColor,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: 19, color: context.accentColor),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    this.highlight = false,
    this.onTap,
  });

  final String label;
  final String value;
  final bool highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        Text(
          value,
          style: AppTypography.editorialHeadline(
            highlight ? context.accentColor : context.inkPrimary,
          ).copyWith(fontSize: 22),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: highlight ? context.accentColor : context.inkSecondary,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                fontSize: 10.5,
              ),
        ),
      ],
    );

    if (onTap == null) return Expanded(child: content);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
          child: content,
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: context.hairlineColor);
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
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
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? context.accentColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected ? AppSpacing.accentGlow(alpha: 0.22) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : context.inkSecondary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? Colors.white : context.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
