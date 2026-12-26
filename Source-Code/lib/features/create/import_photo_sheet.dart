import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/services/media_import_service.dart';
import '../../state/picora_controller.dart';

/// Bottom sheet allowing users to import a real photo via Gallery/Camera
/// or log a quick curated sample entry into their Picora library.
Future<void> showImportPhotoSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => const _ImportPhotoSheetBody(),
  );
}

class _ImportPhotoSheetBody extends StatefulWidget {
  const _ImportPhotoSheetBody();

  @override
  State<_ImportPhotoSheetBody> createState() => _ImportPhotoSheetBodyState();
}

class _ImportPhotoSheetBodyState extends State<_ImportPhotoSheetBody> {
  final _importer = MediaImportService();
  final _titleCtrl = TextEditingController();
  final _locCtrl = TextEditingController();
  final _captionCtrl = TextEditingController();

  String _category = 'Architecture';
  String? _selectedAlbumId;
  String? _importedBase64;
  String? _selectedAsset;
  bool _loading = false;
  String? _inlineError;

  static const _sampleAssets = [
    'assets/images/culture_bharatanatyam.jpg',
    'assets/images/culture_brihadeeswarar.jpg',
    'assets/images/culture_nataraja.jpg',
    'assets/images/culture_taj_mahal.jpg',
    'assets/images/culture_kathakali.jpg',
    'assets/images/culture_sitar.jpg',
    'assets/images/culture_diwali.jpg',
    'assets/images/culture_pongal.jpg',
    'assets/images/culture_silk_saree.jpg',
    'assets/images/culture_painting.jpg',
    'assets/images/culture_ajanta.jpg',
    'assets/images/culture_handicrafts.jpg',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locCtrl.dispose();
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    setState(() {
      _loading = true;
      _inlineError = null;
    });
    try {
      final result = await _importer.pickImage(source: source);
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (result != null) {
          _importedBase64 = result.base64Data;
          _selectedAsset = null;
          if (_titleCtrl.text.trim().isEmpty) {
            _titleCtrl.text = 'New Frame';
          }
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _inlineError = context.tr.photoImportFailed;
      });
    }
  }

  void _save() {
    if (_importedBase64 == null && _selectedAsset == null) {
      setState(
        () => _inlineError = 'Pick a photo or select a sample frame first.',
      );
      return;
    }
    setState(() => _inlineError = null);
    final ctrl = context.read<PicoraController>();
    ctrl.addPhoto(
      title: _titleCtrl.text.trim().isEmpty ? 'Untitled Frame' : _titleCtrl.text,
      caption: _captionCtrl.text,
      location: _locCtrl.text.trim().isEmpty ? 'Tamil Nadu, India' : _locCtrl.text,
      category: _category,
      tags: const ['Film Grain'],
      albumId: _selectedAlbumId,
      assetPath: _selectedAsset,
      imageBase64: _importedBase64,
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added new frame to your gallery')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final inset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 4, 24, inset + 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add to Picora',
            style: AppTypography.editorialHeadline(context.inkPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            'Import from your device or start with a frame from the film roll.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Gallery'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Camera'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_inlineError != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                    size: 18,
                    color: AppColors.crimson,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _inlineError!,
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
          if (_loading)
            Stack(
              alignment: Alignment.center,
              children: [
                PicoraShimmerBox(
                  height: 140,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(16),
                ),
                const PicoraLoadingPulse(),
              ],
            )
          else if (_importedBase64 != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: Image.memory(
                  base64Decode(_importedBase64!),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else ...[
            Text(
              'Or pick a sample frame',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _sampleAssets.length,
                separatorBuilder: (ctx, i) => const SizedBox(width: 10),
                itemBuilder: (ctx, i) {
                  final path = _sampleAssets[i];
                  final active = _selectedAsset == path;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedAsset = path;
                      _importedBase64 = null;
                    }),
                    child: Container(
                      width: 66,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: active
                              ? context.accentColor
                              : context.hairlineColor,
                          width: active ? 2.4 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Image.asset(path, fit: BoxFit.cover),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _titleCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Title',
              hintText: 'e.g. Afternoon Shadows',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _locCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Location',
              hintText: 'e.g. Thanjavur, Tamil Nadu',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _captionCtrl,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Story note',
              hintText: 'Optional reflection or light conditions…',
            ),
          ),
          const SizedBox(height: 14),
          Text('Category', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: AppConstants.photoCategories
                .where((c) => c != 'All')
                .map(
                  (cat) => ChoiceChip(
                    label: Text(cat),
                    selected: _category == cat,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _category = cat),
                  ),
                )
                .toList(),
          ),
          if (ctrl.albums.isNotEmpty) ...[
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedAlbumId,
              decoration: const InputDecoration(labelText: 'Collection (optional)'),
              items: ctrl.albums
                  .map(
                    (a) => DropdownMenuItem(value: a.id, child: Text(a.title)),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedAlbumId = v),
            ),
          ],
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('Save to Library'),
            ),
          ),
        ],
      ),
    );
  }
}
