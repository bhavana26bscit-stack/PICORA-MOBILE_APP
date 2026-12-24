import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/picora_button.dart';
import '../../../../core/widgets/picora_controls.dart';
import '../../../albums/presentation/controllers/albums_controller.dart';
import '../../../albums/presentation/widgets/album_form_dialog.dart';
import '../../domain/entities/photo_item.dart';
import '../controllers/gallery_controller.dart';

/// Multi-select sheet allowing users to assign a photo to one or more albums.
class AlbumAssignSheet extends ConsumerStatefulWidget {
  const AlbumAssignSheet({required this.photo, super.key});

  final PhotoItem photo;

  @override
  ConsumerState<AlbumAssignSheet> createState() => _AlbumAssignSheetState();
}

class _AlbumAssignSheetState extends ConsumerState<AlbumAssignSheet> {
  late Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = Set<String>.from(widget.photo.albumIds);
  }

  Future<void> _createAlbumInline() async {
    final created = await showAlbumFormDialog(context, ref);
    if (created != null && mounted) {
      setState(() => _selectedIds.add(created.id));
    }
  }

  Future<void> _save() async {
    final result =
        await ref.read(galleryControllerProvider.notifier).updateAlbums(
              photoId: widget.photo.id,
              albumIds: _selectedIds.toList(),
            );
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
        Navigator.of(context).pop();
        showPicoraSnackBar(context, 'Album membership updated');
      },
      onFailure: (failure) => showPicoraSnackBar(context, failure.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final albumsAsync = ref.watch(albumsControllerProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Add to albums',
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              TextButton.icon(
                onPressed: _createAlbumInline,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          albumsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Text('$error'),
            data: (albums) {
              if (albums.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Text(
                    'No albums yet. Create one to organize this photo.',
                    style: theme.textTheme.bodyMedium,
                  ),
                );
              }
              return ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: albums.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final album = albums[index];
                    final checked = _selectedIds.contains(album.id);
                    return CheckboxListTile(
                      value: checked,
                      contentPadding: EdgeInsets.zero,
                      title: Text(album.name, style: theme.textTheme.titleSmall),
                      subtitle: album.description.isEmpty
                          ? null
                          : Text(
                              album.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                      onChanged: (value) {
                        setState(() {
                          if (value ?? false) {
                            _selectedIds.add(album.id);
                          } else {
                            _selectedIds.remove(album.id);
                          }
                        });
                      },
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          PicoraButton(
            label: AppStrings.save,
            icon: Icons.check_rounded,
            isExpanded: true,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
