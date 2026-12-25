import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/picora_motion.dart';
import '../../state/picora_controller.dart';

/// Creator Profile, archive stats, theme switcher, display preferences, and data controls.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showEditProfileSheet(
      BuildContext context, PicoraController ctrl) async {
    final p = ctrl.profile;
    final nameCtrl = TextEditingController(text: p.name);
    final handleCtrl = TextEditingController(text: p.handle);
    final locCtrl = TextEditingController(text: p.location);
    final bioCtrl = TextEditingController(text: p.bio);
    final gearCtrl = TextEditingController(text: p.primaryCamera);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final inset = MediaQuery.viewInsetsOf(ctx).bottom;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 4, 24, inset + 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit Profile',
                style: AppTypography.editorialHeadline(ctx.inkPrimary),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Display name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: handleCtrl,
                decoration: const InputDecoration(labelText: 'Handle'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: locCtrl,
                decoration: const InputDecoration(labelText: 'Base location'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: gearCtrl,
                decoration: const InputDecoration(labelText: 'Primary camera'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bioCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Bio'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    ctrl.updateProfile(
                      p.copyWith(
                        name: nameCtrl.text.trim().isEmpty
                            ? p.name
                            : nameCtrl.text.trim(),
                        handle: handleCtrl.text.trim(),
                        location: locCtrl.text.trim(),
                        primaryCamera: gearCtrl.text.trim(),
                        bio: bioCtrl.text.trim(),
                      ),
                    );
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Save Profile'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final profile = ctrl.profile;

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
                  Row(
                    children: [
                      Text('CREATOR', style: AppTypography.eyebrow(context)),
                      const Spacer(),
                      OutlinedButton.icon(
                        onPressed: () => _showEditProfileSheet(context, ctrl),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
                      border: Border.all(color: context.hairlineColor),
                      boxShadow: AppSpacing.cardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.brandGradient,
                                boxShadow: AppSpacing.accentGlow(alpha: 0.25),
                              ),
                              child: Center(
                                child: Text(
                                  profile.initials,
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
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
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: context.accentColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(Icons.location_on_outlined,
                                          size: 13, color: context.inkMuted),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        child: Text(
                                          profile.location,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (profile.bio.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            profile.bio,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                        if (profile.primaryCamera.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: context.accentSoftColor,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.pillRadius),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.camera_outlined,
                                    size: 14, color: context.accentColor),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    profile.primaryCamera,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.exifMono(
                                      context.accentColor,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Stats strip
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: context.hairlineColor),
                      boxShadow: AppSpacing.cardShadow(context),
                    ),
                    child: Row(
                      children: [
                        _StatCell(
                          label: 'Frames',
                          value: '${ctrl.activePhotos.length}',
                        ),
                        _Divider(),
                        _StatCell(
                          label: 'Albums',
                          value: '${ctrl.albums.length}',
                        ),
                        _Divider(),
                        _StatCell(
                          label: 'Favorites',
                          value: '${ctrl.favoritePhotos.length}',
                        ),
                        _Divider(),
                        _StatCell(
                          label: 'Edited',
                          value: '${ctrl.editedPhotos.length}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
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
                  const SizedBox(height: 22),
                  Text(
                    'Preferences',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Material(
                    color: context.surfaceColor,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: context.hairlineColor),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: ctrl.compactGrid,
                          onChanged: ctrl.setCompactGrid,
                          secondary: const Icon(Icons.grid_on_rounded),
                          title: const Text('Compact 3-column feed'),
                          subtitle: const Text(
                            'Show denser contact-sheet tiles on Home',
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.offline_pin_outlined),
                          title: const Text('Offline-first archive'),
                          subtitle: const Text(
                            'All frames, edits, and notes are stored locally',
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: context.accentSoftColor,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.pillRadius),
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
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.play_circle_outline_rounded),
                          title: const Text('Replay introduction'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: ctrl.replayOnboarding,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.auto_awesome_outlined),
                          title: const Text('Replay splash screen'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: ctrl.replaySplash,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.logout_rounded),
                          title: const Text('Sign out'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: ctrl.signOut,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.restore_rounded),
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
                          leading: const Icon(Icons.info_outline_rounded),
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
                  const SizedBox(height: AppSpacing.bottomNavInset),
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

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.editorialHeadline(context.inkPrimary)
                .copyWith(fontSize: 22),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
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
