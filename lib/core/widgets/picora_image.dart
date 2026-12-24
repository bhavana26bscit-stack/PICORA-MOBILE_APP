import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Unified image renderer that displays bundled assets or imported local files.
class PicoraImage extends StatelessWidget {
  const PicoraImage({
    required this.path,
    required this.isAsset,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    super.key,
  });

  final String path;
  final bool isAsset;
  final BoxFit fit;
  final double? width;
  final double? height;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final fallback = _PhotoFallback(width: width, height: height);

    if (isAsset) {
      return Image.asset(
        path,
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    final file = File(path);
    return Image.file(
      file,
      fit: fit,
      width: width,
      height: height,
      alignment: alignment,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback({this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      color: colors.surfaceContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        color: colors.onSurfaceVariant,
        size: 26,
      ),
    );
  }
}
