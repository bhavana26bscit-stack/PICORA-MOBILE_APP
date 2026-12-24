import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/picora_controls.dart';
import '../../../albums/presentation/controllers/albums_controller.dart';
import '../../../gallery/presentation/controllers/gallery_controller.dart';
import '../controllers/settings_controller.dart';

/// Settings screen for appearance, gallery layout density, and library stats.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.resetSampleData),
        content: const Text(AppStrings.resetSampleDataMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(albumsControllerProvider.notifier).resetToSampleAlbums();
    await ref.read(galleryControllerProvider.notifier).resetToSampleLibrary();
    if (!context.mounted) return;
    showPicoraSnackBar(context, 'Sample library restored');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final settings = ref.watch(settingsControllerProvider);
    final photos = ref.watch(galleryControllerProvider).asData?.value ?? const [];
    final albums = ref.watch(albumsControllerProvider).asData?.value ?? const [];
    final tags = ref.watch(libraryTagCountsProvider);
    final favoritesCount = photos.where((p) => p.isFavorite).length;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            Text(
              AppStrings.settingsTitle,
              style: theme.textTheme.displaySmall,
            ),
            const SizedBox(height: 2),
            Text(
              'Personalize how Picora looks and organizes photos',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            // Stats card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(label: 'Photos', value: '${photos.length}'),
                    _StatItem(label: 'Favorites', value: '$favoritesCount'),
                    _StatItem(label: 'Albums', value: '${albums.length}'),
                    _StatItem(label: 'Tags', value: '${tags.length}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(AppStrings.appearanceSection, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_rounded, size: 18),
                        label: Text(AppStrings.themeSystem),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined, size: 18),
                        label: Text(AppStrings.themeLight),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined, size: 18),
                        label: Text(AppStrings.themeDark),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (selection) => ref
                        .read(settingsControllerProvider.notifier)
                        .setThemeMode(selection.first),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(AppStrings.layoutSection, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Card(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.gridDensity,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<int>(
                            segments: const [
                              ButtonSegment(value: 2, label: Text('2 cols')),
                              ButtonSegment(value: 3, label: Text('3 cols')),
                              ButtonSegment(value: 4, label: Text('4 cols')),
                            ],
                            selected: {settings.gridColumns},
                            onSelectionChanged: (selection) => ref
                                .read(settingsControllerProvider.notifier)
                                .setGridColumns(selection.first),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text(AppStrings.showPhotoTitles),
                    subtitle: const Text(
                      'Display subtle title captions in 2 and 3 column grids',
                    ),
                    value: settings.showPhotoTitles,
                    onChanged: (value) => ref
                        .read(settingsControllerProvider.notifier)
                        .setShowPhotoTitles(value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(AppStrings.librarySection, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Card(
              child: ListTile(
                leading: Icon(Icons.restore_rounded, color: colors.primary),
                title: const Text(AppStrings.resetSampleData),
                subtitle: const Text(
                  'Re-seed the starter editorial gallery and albums',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _confirmReset(context, ref),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(AppStrings.aboutSection, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Card(
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: AppSpacing.borderRadiusSm,
                  ),
                  child: Icon(
                    Icons.camera_outlined,
                    color: colors.primary,
                    size: 22,
                  ),
                ),
                title: const Text(AppConstants.appName),
                subtitle: const Text(
                  '${AppConstants.appTagline}\nVersion ${AppConstants.appVersion}',
                ),
                isThreeLine: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
