import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/picora_button.dart';
import '../../../../core/widgets/picora_controls.dart';
import '../../../albums/presentation/controllers/albums_controller.dart';
import '../../domain/entities/photo_item.dart';
import '../controllers/gallery_controller.dart';

/// Bottom sheet displaying photo metadata and letting users edit title, place, and notes.
class PhotoMetadataSheet extends ConsumerStatefulWidget {
  const PhotoMetadataSheet({required this.photo, super.key});

  final PhotoItem photo;

  @override
  ConsumerState<PhotoMetadataSheet> createState() => _PhotoMetadataSheetState();
}

class _PhotoMetadataSheetState extends ConsumerState<PhotoMetadataSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.photo.title);
    _locationController = TextEditingController(text: widget.photo.location);
    _notesController = TextEditingController(text: widget.photo.notes);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final result =
        await ref.read(galleryControllerProvider.notifier).updateDetails(
              photoId: widget.photo.id,
              title: _titleController.text,
              location: _locationController.text,
              notes: _notesController.text,
            );

    if (!mounted) return;
    setState(() => _saving = false);

    result.fold(
      onSuccess: (_) {
        Navigator.of(context).pop();
        showPicoraSnackBar(context, 'Photo details saved');
      },
      onFailure: (failure) => showPicoraSnackBar(context, failure.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final albums = ref.watch(albumsControllerProvider).asData?.value ?? const [];
    final assignedAlbums =
        albums.where((a) => widget.photo.albumIds.contains(a.id)).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Photo details', style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  _MetaPill(
                    icon: Icons.calendar_today_outlined,
                    label: DateFormatter.dateTime(widget.photo.capturedAt),
                  ),
                  _MetaPill(
                    icon: widget.photo.isAsset
                        ? Icons.auto_awesome_outlined
                        : Icons.smartphone_outlined,
                    label: widget.photo.isAsset
                        ? 'Starter collection'
                        : 'Device photo',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _titleController,
                maxLength: AppConstants.maxTitleLength,
                validator: Validators.photoTitle,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  prefixIcon: Icon(Icons.place_outlined, size: 19),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                maxLength: AppConstants.maxNotesLength,
                decoration: const InputDecoration(
                  labelText: 'Caption or notes',
                  alignLabelWithHint: true,
                ),
              ),
              if (assignedAlbums.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text('Albums', style: theme.textTheme.labelMedium),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: assignedAlbums
                      .map(
                        (album) => Chip(
                          avatar: Icon(
                            Icons.collections_bookmark_outlined,
                            size: 14,
                            color: colors.primary,
                          ),
                          label: Text(album.name),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
              ],
              if (widget.photo.tags.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text('Tags', style: theme.textTheme.labelMedium),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: widget.photo.tags
                      .map(
                        (tag) => Chip(
                          label: Text('#$tag'),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              PicoraButton(
                label: _saving ? 'Saving…' : AppStrings.save,
                icon: Icons.check_rounded,
                isExpanded: true,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: const BorderRadius.all(Radius.circular(AppSpacing.radiusPill)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colors.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(label, style: textTheme.labelSmall),
        ],
      ),
    );
  }
}
