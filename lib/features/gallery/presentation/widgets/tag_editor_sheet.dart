import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/picora_button.dart';
import '../../../../core/widgets/picora_controls.dart';
import '../../domain/entities/photo_item.dart';
import '../controllers/gallery_controller.dart';

/// Bottom sheet for adding, removing, and suggesting photo tags.
class TagEditorSheet extends ConsumerStatefulWidget {
  const TagEditorSheet({required this.photo, super.key});

  final PhotoItem photo;

  @override
  ConsumerState<TagEditorSheet> createState() => _TagEditorSheetState();
}

class _TagEditorSheetState extends ConsumerState<TagEditorSheet> {
  final _tagController = TextEditingController();
  late List<String> _tags;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _tags = List<String>.from(widget.photo.tags);
  }

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  void _addTag(String raw) {
    final error = Validators.tagName(raw);
    if (error != null) {
      setState(() => _errorText = error);
      return;
    }
    final normalized = Validators.normalizeTag(raw);
    setState(() {
      _errorText = null;
      if (!_tags.contains(normalized)) {
        _tags.add(normalized);
        _tags.sort();
      }
      _tagController.clear();
    });
  }

  Future<void> _save() async {
    final result =
        await ref.read(galleryControllerProvider.notifier).updateTags(
              photoId: widget.photo.id,
              tags: _tags,
            );
    if (!mounted) return;
    result.fold(
      onSuccess: (_) => Navigator.of(context).pop(),
      onFailure: (failure) => showPicoraSnackBar(context, failure.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allTags = ref
        .watch(libraryTagCountsProvider)
        .map((entry) => entry.key)
        .where((tag) => !_tags.contains(tag))
        .toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Manage tags', style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Add descriptive keywords so this photo is effortless to find later.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _addTag,
                    decoration: InputDecoration(
                      hintText: 'Add tag (e.g. sunset, film)',
                      prefixText: '# ',
                      errorText: _errorText,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton.filled(
                  tooltip: 'Add tag',
                  onPressed: () => _addTag(_tagController.text),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Active tags', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            if (_tags.isEmpty)
              Text(
                'No tags yet.',
                style: theme.textTheme.bodyMedium,
              )
            else
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: _tags
                    .map(
                      (tag) => InputChip(
                        label: Text('#$tag'),
                        onDeleted: () => setState(() => _tags.remove(tag)),
                      ),
                    )
                    .toList(),
              ),
            if (allTags.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text('Suggestions from library', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: allTags
                    .take(12)
                    .map(
                      (tag) => ActionChip(
                        label: Text('+ #$tag'),
                        onPressed: () => _addTag(tag),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            PicoraButton(
              label: AppStrings.done,
              icon: Icons.check_rounded,
              isExpanded: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
