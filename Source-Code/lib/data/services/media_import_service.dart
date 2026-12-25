import 'dart:convert';

import 'package:image_picker/image_picker.dart';

/// Cross-platform media import service wrapping image_picker.
class MediaImportService {
  MediaImportService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<ImportedMedia?> pickImage({required ImageSource source}) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (file == null) return null;
      final bytes = await file.readAsBytes();
      return ImportedMedia(
        name: file.name,
        base64Data: base64Encode(bytes),
        sizeBytes: bytes.length,
      );
    } catch (_) {
      return null;
    }
  }
}

class ImportedMedia {
  const ImportedMedia({
    required this.name,
    required this.base64Data,
    required this.sizeBytes,
  });

  final String name;
  final String base64Data;
  final int sizeBytes;
}
