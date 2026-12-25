import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/picora_motion.dart';
import '../../state/picora_controller.dart';

/// Complete blue-and-white Settings screen covering Account Information,
/// Language Selection (English / Tamil / Hindi), Theme Preference (System / Light / Dark),
/// Privacy Settings, Help & Support (FAQ, Policy, Contact), and Logout.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
                    ctx.tr.changePassword,
                    style: AppTypography.editorialHeadline(ctx.inkPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ctx.tr.changePasswordSub,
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
                        (v == null || v.isEmpty) ? ctx.tr.errPasswordRequired : null,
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
                        return ctx.tr.errPasswordShort;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: confirmCtrl,
                    obscureText: obscureNew,
                    decoration: InputDecoration(
                      labelText: ctx.tr.confirmPassword,
                      prefixIcon: const Icon(Icons.verified_user_outlined, size: 20),
                    ),
                    validator: (v) {
                      if (v != newCtrl.text) return ctx.tr.errPasswordsMismatch;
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
                        child: Text(saving ? 'Updating…' : ctx.tr.saveChanges),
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

  void _showHelpSheet(BuildContext context) {
    final tr = context.tr;
    final faqs = const [
      (
        q: 'How are my saved places and photos stored?',
        a: 'Picora is 100% offline-first. Your saved places, collections, profile details, and edits persist privately on this device via local storage — no external cloud login or Firebase is required.'
      ),
      (
        q: 'How do I switch between English, Tamil, and Hindi?',
        a: 'Select English, தமிழ், or हिन्दी in Language Selection right inside Settings or Profile. Every page title, label, button, and navigation item updates instantly.'
      ),
      (
        q: 'Why does the Map ask for location access?',
        a: 'Location permission allows the interactive map to center on your current GPS position and calculate real distances to featured destinations. You can toggle this anytime under Privacy Settings.'
      ),
      (
        q: 'How do I keep my account safe?',
        a: 'Passwords are protected with per-user random salt and SHA-256 hashing. Use Change password here whenever you want to update your credentials.'
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.45,
        builder: (ctx, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          children: [
            Text(
              tr.helpFaq,
              style: AppTypography.editorialHeadline(ctx.inkPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              tr.helpFaqSub,
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ...faqs.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: ctx.surfaceMutedColor.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: ctx.hairlineColor),
                ),
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: Text(
                    item.q,
                    style: Theme.of(ctx).textTheme.titleSmall,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    Text(
                      item.a,
                      style: Theme.of(ctx).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLegalSheet(BuildContext context, String title, String content) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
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
              Text(title, style: AppTypography.editorialHeadline(ctx.inkPrimary)),
              const SizedBox(height: AppSpacing.sm),
              Text(content, style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('OK'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(
    BuildContext context,
    PicoraController ctrl,
  ) async {
    final tr = context.tr;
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
            Expanded(child: Text(tr.logoutDialogTitle)),
          ],
        ),
        content: Text(
          tr.logoutDialogBody,
          style: Theme.of(ctx).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.crimson,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(tr.logOut),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
      await ctrl.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final tr = context.tr;
    final profile = ctrl.profile;
    final account = ctrl.currentAccount;
    final currentLang = AppLocalizations.infoFor(ctrl.languageCode);

    return Scaffold(
      backgroundColor: context.canvasColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Pinned Header
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.pageGutter,
                AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                border: Border(bottom: BorderSide(color: context.hairlineColor)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navyShadow.withValues(
                      alpha: context.isDark ? 0.25 : 0.04,
                    ),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: context.inkPrimary,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr.settingsEyebrow,
                          style: AppTypography.eyebrow(context)
                              .copyWith(fontSize: 9.5),
                        ),
                        Text(
                          tr.settingsTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Settings Body
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.gutter(context),
                      AppSpacing.lg,
                      AppSpacing.gutter(context),
                      AppSpacing.xxl,
                    ),
                children: [
                  // 1. Account Information
                  FadeSlideIn(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(title: tr.accountInfoSection),
                        const SizedBox(height: 8),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.cardRadius),
                            boxShadow: AppSpacing.cardShadow(context),
                          ),
                          child: Material(
                            color: context.surfaceColor,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.cardRadius),
                              side: BorderSide(color: context.hairlineColor),
                            ),
                            child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Row(
                                  children: [
                                    _MiniAvatar(
                                      initials: profile.initials,
                                      avatarBase64: profile.avatarBase64,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            profile.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          Text(
                                            profile.handle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: context.accentColor,
                                            ),
                                          ),
                                          if (account != null)
                                            Text(
                                              account.email,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (account != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: context.accentSoftColor,
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.pillRadius,
                                          ),
                                        ),
                                        child: Text(
                                          tr.active,
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: context.accentColor,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (account != null) ...[
                                const Divider(height: 1),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 14,
                                        color: context.inkMuted,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '${tr.lblMemberSince}: ${Formatters.monthYear(account.createdAt)}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        account.provider.toUpperCase(),
                                        style: AppTypography.exifMono(
                                          context.inkMuted,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const Divider(height: 1),
                              ListTile(
                                leading: const _SettingIcon(
                                  icon: Icons.lock_reset_rounded,
                                ),
                                title: Text(tr.changePassword),
                                subtitle: Text(tr.changePasswordSub),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: () =>
                                    _showChangePasswordSheet(context, ctrl),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: const _SettingIcon(
                                  icon: Icons.notifications_none_rounded,
                                ),
                                title: Text(tr.notificationsTitle),
                                subtitle: Text(
                                  tr.unreadCountLabel(
                                    ctrl.unreadNotificationCount,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (ctrl.unreadNotificationCount > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: context.accentColor,
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.pillRadius,
                                          ),
                                        ),
                                        child: Text(
                                          '${ctrl.unreadNotificationCount}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.chevron_right_rounded),
                                  ],
                                ),
                                onTap: () =>
                                    AppRouter.openNotifications(context),
                              ),
                            ],
                          ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // 2. Language Selection
                  _SectionTitle(title: tr.languagePreferences),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: context.hairlineColor),
                      boxShadow: AppSpacing.cardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const _SettingIcon(icon: Icons.language_rounded),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentLang.nativeName,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${currentLang.englishName} · ${currentLang.region}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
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
                          children:
                              AppLocalizations.supportedLanguages.map((lang) {
                            final selected = ctrl.languageCode == lang.code;
                            return ChoiceChip(
                              label: Text(lang.nativeName),
                              selected: selected,
                              showCheckmark: false,
                              selectedColor: context.accentColor,
                              backgroundColor: context.surfaceMutedColor,
                              labelStyle: TextStyle(
                                fontSize: 12.5,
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
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        AppLocalizations(lang.code)
                                            .languageChangedMsg(lang),
                                      ),
                                    ),
                                  );
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // 3. Theme Preference
                  _SectionTitle(title: tr.appearance),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: context.hairlineColor),
                      boxShadow: AppSpacing.cardShadow(context),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: context.surfaceMutedColor,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              _ThemeSegment(
                                icon: Icons.brightness_auto_outlined,
                                label: tr.themeSystem,
                                selected: ctrl.themeMode == ThemeMode.system,
                                onTap: () => ctrl.setThemeMode(ThemeMode.system),
                              ),
                              _ThemeSegment(
                                icon: Icons.light_mode_outlined,
                                label: tr.themeLight,
                                selected: ctrl.themeMode == ThemeMode.light,
                                onTap: () => ctrl.setThemeMode(ThemeMode.light),
                              ),
                              _ThemeSegment(
                                icon: Icons.dark_mode_outlined,
                                label: tr.themeDark,
                                selected: ctrl.themeMode == ThemeMode.dark,
                                onTap: () => ctrl.setThemeMode(ThemeMode.dark),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Material(
                          type: MaterialType.transparency,
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: ctrl.compactGrid,
                            onChanged: ctrl.setCompactGrid,
                            secondary: const _SettingIcon(
                              icon: Icons.grid_on_rounded,
                            ),
                            title: Text(tr.compactGrid),
                            subtitle: Text(tr.compactGridSub),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // 4. Privacy Settings
                  _SectionTitle(title: tr.privacySettings),
                  const SizedBox(height: 8),
                  Material(
                    color: context.surfaceColor,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      side: BorderSide(color: context.hairlineColor),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: ctrl.privateProfile,
                          onChanged: ctrl.setPrivateProfile,
                          secondary: const _SettingIcon(
                            icon: Icons.shield_outlined,
                          ),
                          title: Text(tr.privateProfile),
                          subtitle: Text(tr.privateProfileSub),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          value: ctrl.locationEnabled,
                          onChanged: ctrl.setLocationEnabled,
                          secondary: const _SettingIcon(
                            icon: Icons.location_on_outlined,
                          ),
                          title: Text(tr.locationAccess),
                          subtitle: Text(tr.locationAccessSub),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          value: ctrl.autoSaveExif,
                          onChanged: ctrl.setAutoSaveExif,
                          secondary: const _SettingIcon(
                            icon: Icons.camera_enhance_outlined,
                          ),
                          title: Text(tr.preserveExif),
                          subtitle: Text(tr.preserveExifSub),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          value: ctrl.analyticsEnabled,
                          onChanged: ctrl.setAnalyticsEnabled,
                          secondary: const _SettingIcon(
                            icon: Icons.analytics_outlined,
                          ),
                          title: Text(tr.analyticsOption),
                          subtitle: Text(tr.analyticsOptionSub),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          value: ctrl.wifiOnlyBackup,
                          onChanged: ctrl.setWifiOnlyBackup,
                          secondary: const _SettingIcon(icon: Icons.wifi_rounded),
                          title: Text(tr.wifiOnlySync),
                          subtitle: Text(tr.wifiOnlySyncSub),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const _SettingIcon(
                            icon: Icons.history_rounded,
                          ),
                          title: Text(tr.clearSearchHistory),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            ctrl.clearSearchHistory();
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(tr.searchHistoryCleared),
                                ),
                              );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // 5. Help & Support
                  _SectionTitle(title: tr.helpAndSupport),
                  const SizedBox(height: 8),
                  Material(
                    color: context.surfaceColor,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      side: BorderSide(color: context.hairlineColor),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const _SettingIcon(
                            icon: Icons.help_outline_rounded,
                          ),
                          title: Text(tr.helpFaq),
                          subtitle: Text(tr.helpFaqSub),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _showHelpSheet(context),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const _SettingIcon(
                            icon: Icons.mail_outline_rounded,
                          ),
                          title: Text(tr.contactSupport),
                          subtitle: const Text('support@picora.app'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(content: Text(tr.supportSentMsg)),
                              );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const _SettingIcon(
                            icon: Icons.privacy_tip_outlined,
                          ),
                          title: Text(tr.privacyPolicy),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _showLegalSheet(
                            context,
                            tr.privacyPolicy,
                            'Picora keeps all your photographs, saved destinations, collections, language preferences, and account details privately on this device. Your password is protected with a per-user random salt and SHA-256 hash. No third-party tracking or Firebase SDK is used.',
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const _SettingIcon(
                            icon: Icons.description_outlined,
                          ),
                          title: Text(tr.termsOfService),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _showLegalSheet(
                            context,
                            tr.termsOfService,
                            'You retain full ownership of any photos, captions, and collections created inside Picora. You can modify, export, reset, or delete your local archive at any time from Settings.',
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const _SettingIcon(
                            icon: Icons.auto_awesome_outlined,
                          ),
                          title: Text(tr.replaySplash),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).popUntil((r) => r.isFirst);
                            ctrl.replaySplash();
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const _SettingIcon(icon: Icons.restore_rounded),
                          title: Text(tr.resetLibrary),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            ctrl.resetDemoLibrary();
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(content: Text(tr.libraryResetMsg)),
                              );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const _SettingIcon(
                            icon: Icons.info_outline_rounded,
                          ),
                          title: Text(tr.aboutPicora),
                          subtitle: Text('Version ${AppConstants.appVersion}'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => showAboutDialog(
                            context: context,
                            applicationName: AppConstants.appName,
                            applicationVersion: AppConstants.appVersion,
                            applicationLegalese: tr.tagline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // 6. Log Out
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmLogout(context, ctrl),
                      icon: const Icon(Icons.logout_rounded, size: 19),
                      label: Text(tr.logOut),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.crimson,
                        backgroundColor:
                            AppColors.crimson.withValues(alpha: 0.06),
                        side: BorderSide(
                          color: AppColors.crimson.withValues(alpha: 0.30),
                          width: 1.2,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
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
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon({required this.icon});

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

class _MiniAvatar extends StatelessWidget {
  const _MiniAvatar({
    required this.initials,
    required this.avatarBase64,
  });

  final String initials;
  final String? avatarBase64;

  @override
  Widget build(BuildContext context) {
    if (avatarBase64 != null && avatarBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(avatarBase64!);
        return ClipOval(
          child: SizedBox(
            width: 52,
            height: 52,
            child: Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true),
          ),
        );
      } catch (_) {}
    }
    return Container(
      width: 52,
      height: 52,
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ThemeSegment extends StatelessWidget {
  const _ThemeSegment({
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
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? context.accentColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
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
                    fontSize: 12,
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
