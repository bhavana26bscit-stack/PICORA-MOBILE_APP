import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/photo_image.dart';
import '../../data/models/photo_edit_params.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';

/// Interactive Darkroom Photo Studio with real-time GPU ColorFilter presets,
/// fine tone sliders, aspect-ratio frame preview, hold-to-compare, and persistent save.
class PhotoStudioScreen extends StatefulWidget {
  const PhotoStudioScreen({super.key, required this.photoId});

  final String photoId;

  @override
  State<PhotoStudioScreen> createState() => _PhotoStudioScreenState();
}

class _PhotoStudioScreenState extends State<PhotoStudioScreen> {
  late PhotoEditParams _draft;
  int _tab = 0; // 0 = Presets, 1 = Adjust, 2 = Crop
  bool _comparingOriginal = false;
  int _activeSliderIdx = 0;

  static const _sliderDefs = [
    _SliderDef('Exposure', Icons.wb_sunny_outlined, -0.5, 0.5),
    _SliderDef('Contrast', Icons.contrast_rounded, -0.5, 0.5),
    _SliderDef('Saturation', Icons.palette_outlined, -1.0, 0.8),
    _SliderDef('Warmth', Icons.thermostat_outlined, -0.5, 0.5),
    _SliderDef('Fade', Icons.blur_on_rounded, 0.0, 0.5),
    _SliderDef('Vignette', Icons.vignette_rounded, 0.0, 0.6),
  ];

  @override
  void initState() {
    super.initState();
    final photo = context.read<PicoraController>().photoById(widget.photoId);
    _draft = photo?.edits ?? PhotoEditParams.identity;
  }

  double _sliderValue(int idx) => switch (idx) {
        0 => _draft.brightness,
        1 => _draft.contrast,
        2 => _draft.saturation,
        3 => _draft.warmth,
        4 => _draft.fade,
        _ => _draft.vignette,
      };

  void _setSliderValue(int idx, double value) {
    setState(() {
      _draft = switch (idx) {
        0 => _draft.copyWith(brightness: value),
        1 => _draft.copyWith(contrast: value),
        2 => _draft.copyWith(saturation: value),
        3 => _draft.copyWith(warmth: value),
        4 => _draft.copyWith(fade: value),
        _ => _draft.copyWith(vignette: value),
      };
    });
  }

  void _applyPreset(FilmPreset preset) {
    HapticFeedback.selectionClick();
    setState(() {
      _draft = _draft.copyWith(
        presetId: preset.id,
        brightness: preset.brightness,
        contrast: preset.contrast,
        saturation: preset.saturation,
        warmth: preset.warmth,
        fade: preset.fade,
        vignette: preset.vignette,
      );
    });
  }

  double? _aspectRatioFor(String aspectId) {
    for (final opt in AppConstants.aspectOptions) {
      if (opt.id == aspectId) return opt.ratio;
    }
    return null;
  }

  void _save() {
    HapticFeedback.mediumImpact();
    context.read<PicoraController>().updatePhotoEdits(widget.photoId, _draft);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Studio grade saved to library')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = context.watch<PicoraController>().photoById(widget.photoId);
    if (photo == null) {
      return const Scaffold(
        backgroundColor: AppColors.darkCanvas,
        body: Center(
          child: Text('Frame not found', style: TextStyle(color: Colors.white)),
        ),
      );
    }

    final frameRatio = _aspectRatioFor(_draft.aspectId) ?? photo.aspectRatio;
    final sliderDef = _sliderDefs[_activeSliderIdx];
    final currentVal = _sliderValue(_activeSliderIdx);

    return Scaffold(
      backgroundColor: AppColors.darkCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.darkCanvas,
        foregroundColor: AppColors.darkInk,
        title: const Text(
          'Darkroom Studio',
          style: TextStyle(color: AppColors.darkInk, fontSize: 16.5),
        ),
        actions: [
          TextButton(
            onPressed: _draft.isEdited
                ? () {
                    HapticFeedback.lightImpact();
                    setState(() => _draft = PhotoEditParams.identity);
                  }
                : null,
            child: Text(
              'Reset',
              style: TextStyle(
                color: _draft.isEdited
                    ? AppColors.darkInkSecondary
                    : AppColors.darkInkMuted,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.terracottaLight,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              ),
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Live canvas preview
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  GestureDetector(
                    onTapDown: (_) => setState(() => _comparingOriginal = true),
                    onTapUp: (_) => setState(() => _comparingOriginal = false),
                    onTapCancel: () => setState(() => _comparingOriginal = false),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      child: AspectRatio(
                        aspectRatio: frameRatio.clamp(0.65, 1.85),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: PhotoImage(
                            photo: photo,
                            applyEdits: !_comparingOriginal,
                            overrideEdits: _draft,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: GestureDetector(
                      onTapDown: (_) => setState(() => _comparingOriginal = true),
                      onTapUp: (_) => setState(() => _comparingOriginal = false),
                      onTapCancel: () =>
                          setState(() => _comparingOriginal = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.62),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.compare_rounded,
                                size: 14, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              _comparingOriginal ? 'ORIGINAL' : 'HOLD TO COMPARE',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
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
          ),
          // Control tray
          Container(
            decoration: const BoxDecoration(
              color: AppColors.darkSurface,
              border: Border(top: BorderSide(color: AppColors.darkBorder)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 152,
                    child: switch (_tab) {
                      0 => _buildPresetsTray(photo),
                      1 => _buildAdjustTray(sliderDef, currentVal),
                      _ => _buildCropTray(),
                    },
                  ),
                  const Divider(color: AppColors.darkBorder, height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StudioTab(
                          icon: Icons.filter_vintage_outlined,
                          label: 'Presets',
                          selected: _tab == 0,
                          onTap: () => setState(() => _tab = 0),
                        ),
                        _StudioTab(
                          icon: Icons.tune_rounded,
                          label: 'Adjust',
                          selected: _tab == 1,
                          onTap: () => setState(() => _tab = 1),
                        ),
                        _StudioTab(
                          icon: Icons.crop_rounded,
                          label: 'Frame',
                          selected: _tab == 2,
                          onTap: () => setState(() => _tab = 2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsTray(PhotoItem photo) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      itemCount: AppConstants.filmPresets.length,
      separatorBuilder: (ctx, i) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final preset = AppConstants.filmPresets[index];
        final active = _draft.presetId == preset.id;
        final previewParams = PhotoEditParams(
          presetId: preset.id,
          brightness: preset.brightness,
          contrast: preset.contrast,
          saturation: preset.saturation,
          warmth: preset.warmth,
          fade: preset.fade,
          vignette: preset.vignette,
        );
        return GestureDetector(
          onTap: () => _applyPreset(preset),
          child: SizedBox(
            width: 78,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: active
                            ? AppColors.terracottaLight
                            : AppColors.darkBorder,
                        width: active ? 2.4 : 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: PhotoImage(
                        photo: photo,
                        overrideEdits: previewParams,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  preset.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active
                        ? AppColors.terracottaLight
                        : AppColors.darkInkSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAdjustTray(_SliderDef def, double value) {
    final displayPct = (value * 100).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                def.label,
                style: const TextStyle(
                  color: AppColors.darkInk,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                displayPct > 0 ? '+$displayPct' : '$displayPct',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: AppColors.terracottaLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Slider(
            value: value.clamp(def.min, def.max),
            min: def.min,
            max: def.max,
            onChanged: (v) => _setSliderValue(_activeSliderIdx, v),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _sliderDefs.length,
              separatorBuilder: (ctx, i) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final item = _sliderDefs[idx];
                final active = idx == _activeSliderIdx;
                final modified = _sliderValue(idx).abs() > 0.005;
                return ChoiceChip(
                  avatar: Icon(
                    item.icon,
                    size: 15,
                    color: active ? Colors.white : AppColors.darkInkSecondary,
                  ),
                  label: Text(
                    modified && !active ? '${item.label} •' : item.label,
                  ),
                  selected: active,
                  showCheckmark: false,
                  selectedColor: AppColors.terracottaLight,
                  backgroundColor: AppColors.darkSurfaceMuted,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: active ? Colors.white : AppColors.darkInkSecondary,
                  ),
                  side: BorderSide(
                    color: active
                        ? AppColors.terracottaLight
                        : AppColors.darkBorder,
                  ),
                  onSelected: (_) => setState(() => _activeSliderIdx = idx),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropTray() {
    return Center(
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        children: AppConstants.aspectOptions.map((opt) {
          final active = _draft.aspectId == opt.id;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _draft = _draft.copyWith(aspectId: opt.id));
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: active
                    ? AppColors.terracottaLight
                    : AppColors.darkSurfaceMuted,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: active
                      ? AppColors.terracottaLight
                      : AppColors.darkBorder,
                ),
              ),
              child: Text(
                opt.label,
                style: TextStyle(
                  color: active ? Colors.white : AppColors.darkInk,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StudioTab extends StatelessWidget {
  const _StudioTab({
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
    final color = selected ? AppColors.terracottaLight : AppColors.darkInkMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderDef {
  const _SliderDef(this.label, this.icon, this.min, this.max);
  final String label;
  final IconData icon;
  final double min;
  final double max;
}
