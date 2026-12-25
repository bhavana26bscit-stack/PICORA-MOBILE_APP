import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../data/models/photo_edit_params.dart';
import '../../data/models/photo_item.dart';
import '../theme/app_colors.dart';
import 'film_filter_matrix.dart';
import 'picora_motion.dart';

/// Unified image renderer supporting bundled assets, imported base64 photos,
/// live GPU film color grading, and subtle radial darkroom vignette.
class PhotoImage extends StatefulWidget {
  const PhotoImage({
    super.key,
    required this.photo,
    this.fit = BoxFit.cover,
    this.overrideEdits,
    this.applyEdits = true,
    this.borderRadius,
  });

  final PhotoItem photo;
  final BoxFit fit;
  final PhotoEditParams? overrideEdits;
  final bool applyEdits;
  final BorderRadius? borderRadius;

  @override
  State<PhotoImage> createState() => _PhotoImageState();
}

class _PhotoImageState extends State<PhotoImage> {
  Uint8List? _decodedBytes;
  String? _cachedBase64;

  @override
  void initState() {
    super.initState();
    _syncBytes();
  }

  @override
  void didUpdateWidget(covariant PhotoImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photo.imageBase64 != widget.photo.imageBase64) {
      _syncBytes();
    }
  }

  void _syncBytes() {
    final raw = widget.photo.imageBase64;
    if (raw != null && raw.isNotEmpty && raw != _cachedBase64) {
      _cachedBase64 = raw;
      try {
        _decodedBytes = base64Decode(raw);
      } catch (_) {
        _decodedBytes = null;
      }
    } else if (raw == null || raw.isEmpty) {
      _cachedBase64 = null;
      _decodedBytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final edits = widget.overrideEdits ?? widget.photo.edits;
    final shouldFilter = widget.applyEdits && edits.isEdited;
    final filter = shouldFilter ? FilmFilterMatrix.colorFilter(edits) : null;

    Widget image;
    if (_decodedBytes != null) {
      image = Image.memory(
        _decodedBytes!,
        fit: widget.fit,
        gaplessPlayback: true,
        frameBuilder: _buildFadeInFrame,
        errorBuilder: (ctx, err, stack) => _fallback(ctx),
      );
    } else if (widget.photo.assetPath != null) {
      image = Image.asset(
        widget.photo.assetPath!,
        fit: widget.fit,
        gaplessPlayback: true,
        frameBuilder: _buildFadeInFrame,
        errorBuilder: (ctx, err, stack) => _fallback(ctx),
      );
    } else {
      image = _fallback(context);
    }

    if (filter != null) {
      image = ColorFiltered(colorFilter: filter, child: image);
    }

    final vignette = widget.applyEdits ? edits.vignette : 0.0;
    if (vignette > 0.01) {
      image = Stack(
        fit: StackFit.expand,
        children: [
          image,
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.92,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: (vignette * 1.15).clamp(0, 0.72)),
                  ],
                  stops: const [0.46, 1.0],
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (widget.borderRadius != null) {
      return ClipRRect(borderRadius: widget.borderRadius!, child: image);
    }
    return image;
  }

  Widget _buildFadeInFrame(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) {
    if (wasSynchronouslyLoaded) return child;
    final loaded = frame != null;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!loaded) const PicoraShimmerBox(loop: false),
        AnimatedOpacity(
          opacity: loaded ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: child,
        ),
      ],
    );
  }

  Widget _fallback(BuildContext context) {
    final tone = Color(widget.photo.toneHex);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tone.withValues(alpha: 0.72),
            AppColors.darkCanvas.withValues(alpha: 0.85),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.photo_outlined,
          color: Colors.white.withValues(alpha: 0.7),
          size: 28,
        ),
      ),
    );
  }
}
