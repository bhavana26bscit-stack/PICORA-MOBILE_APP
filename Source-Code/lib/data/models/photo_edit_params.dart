/// Non-destructive edit parameters applied in real time via GPU ColorFilter matrices.
class PhotoEditParams {
  const PhotoEditParams({
    this.presetId = 'original',
    this.brightness = 0.0,
    this.contrast = 0.0,
    this.saturation = 0.0,
    this.warmth = 0.0,
    this.fade = 0.0,
    this.vignette = 0.0,
    this.aspectId = 'free',
  });

  final String presetId;
  final double brightness; // -0.5 .. 0.5
  final double contrast; // -0.5 .. 0.5
  final double saturation; // -1.0 .. 0.8
  final double warmth; // -0.5 .. 0.5
  final double fade; // 0.0 .. 0.5
  final double vignette; // 0.0 .. 0.6
  final String aspectId;

  static const PhotoEditParams identity = PhotoEditParams();

  bool get isEdited =>
      presetId != 'original' ||
      brightness.abs() > 0.005 ||
      contrast.abs() > 0.005 ||
      saturation.abs() > 0.005 ||
      warmth.abs() > 0.005 ||
      fade.abs() > 0.005 ||
      vignette.abs() > 0.005 ||
      aspectId != 'free';

  PhotoEditParams copyWith({
    String? presetId,
    double? brightness,
    double? contrast,
    double? saturation,
    double? warmth,
    double? fade,
    double? vignette,
    String? aspectId,
  }) =>
      PhotoEditParams(
        presetId: presetId ?? this.presetId,
        brightness: brightness ?? this.brightness,
        contrast: contrast ?? this.contrast,
        saturation: saturation ?? this.saturation,
        warmth: warmth ?? this.warmth,
        fade: fade ?? this.fade,
        vignette: vignette ?? this.vignette,
        aspectId: aspectId ?? this.aspectId,
      );

  Map<String, dynamic> toJson() => {
        'presetId': presetId,
        'brightness': brightness,
        'contrast': contrast,
        'saturation': saturation,
        'warmth': warmth,
        'fade': fade,
        'vignette': vignette,
        'aspectId': aspectId,
      };

  factory PhotoEditParams.fromJson(Map<String, dynamic> json) => PhotoEditParams(
        presetId: json['presetId'] as String? ?? 'original',
        brightness: (json['brightness'] as num?)?.toDouble() ?? 0.0,
        contrast: (json['contrast'] as num?)?.toDouble() ?? 0.0,
        saturation: (json['saturation'] as num?)?.toDouble() ?? 0.0,
        warmth: (json['warmth'] as num?)?.toDouble() ?? 0.0,
        fade: (json['fade'] as num?)?.toDouble() ?? 0.0,
        vignette: (json['vignette'] as num?)?.toDouble() ?? 0.0,
        aspectId: json['aspectId'] as String? ?? 'free',
      );
}
