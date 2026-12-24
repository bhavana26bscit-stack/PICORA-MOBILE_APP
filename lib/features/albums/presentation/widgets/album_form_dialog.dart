import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/picora_controls.dart';
import '../../domain/entities/album.dart';
import '../controllers/albums_controller.dart';

/// Opens a validated dialog to create a new album or edit an existing one.
Future<Album?> showAlbumFormDialog(
  BuildContext context,
  WidgetRef ref, {
  Album? existing,
}) {
  return showDialog<Album>(
    context: context,
    builder: (context) => _AlbumFormDialog(existing: existing),
  );
}

class _AlbumFormDialog extends ConsumerStatefulWidget {
  const _AlbumFormDialog({this.existing});

  final Album? existing;

  @override
  ConsumerState<_AlbumFormDialog> createState() => _AlbumFormDialogState();
}

class _AlbumFormDialogState extends ConsumerState<_AlbumFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  bool _submitting = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _descController =
        TextEditingController(text: widget.existing?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);

    final notifier = ref.read(albumsControllerProvider.notifier);
    final result = _isEditing
        ? await notifier.updateAlbum(
            albumId: widget.existing!.id,
            name: _nameController.text,
            description: _descController.text,
          )
        : await notifier.createAlbum(
            name: _nameController.text,
            description: _descController.text,
          );

    if (!mounted) return;
    setState(() => _submitting = false);

    result.fold(
      onSuccess: (album) => Navigator.of(context).pop(album),
      onFailure: (failure) => showPicoraSnackBar(context, failure.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? AppStrings.renameAlbum : AppStrings.newAlbum),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              maxLength: AppConstants.maxAlbumNameLength,
              validator: Validators.albumName,
              decoration: const InputDecoration(
                labelText: 'Album name',
                hintText: 'e.g. Summer Coast',
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextFormField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Short note about this collection',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(_isEditing ? AppStrings.save : AppStrings.create),
        ),
      ],
    );
  }
}
