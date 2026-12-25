import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/photo_image.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';

/// Offline-first interactive blue-and-white photo atlas mapping every captured location.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _transformCtrl = TransformationController();
  String? _selectedLocationKey;

  // Approximate real-world (latitude, longitude) coordinates for known locations.
  static const Map<String, ({double lat, double lng, String city})> _knownCoords = {
    'nazaré': (lat: 39.60, lng: -9.07, city: 'Nazaré'),
    'nazare': (lat: 39.60, lng: -9.07, city: 'Nazaré'),
    'lisbon': (lat: 38.72, lng: -9.14, city: 'Lisbon'),
    'alfama': (lat: 38.71, lng: -9.13, city: 'Lisbon'),
    'marrakech': (lat: 31.63, lng: -7.98, city: 'Marrakech'),
    'copenhagen': (lat: 55.68, lng: 12.57, city: 'Copenhagen'),
    'kyoto': (lat: 35.01, lng: 135.77, city: 'Kyoto'),
    'gion': (lat: 35.00, lng: 135.78, city: 'Kyoto'),
    'tokyo': (lat: 35.68, lng: 139.69, city: 'Tokyo'),
    'paris': (lat: 48.86, lng: 2.35, city: 'Paris'),
    'london': (lat: 51.51, lng: -0.13, city: 'London'),
    'new york': (lat: 40.71, lng: -74.01, city: 'New York'),
  };

  @override
  void dispose() {
    _transformCtrl.dispose();
    super.dispose();
  }

  ({double lat, double lng, String city}) _coordsFor(PhotoItem photo) {
    final lower = photo.location.toLowerCase();
    for (final entry in _knownCoords.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    // Deterministic fallback coordinate inside temperate band for custom user imports.
    final hash = photo.location.hashCode.abs();
    return (
      lat: 20.0 + (hash % 36),
      lng: -20.0 + ((hash ~/ 37) % 155),
      city: photo.location.split(',').first.trim().isEmpty
          ? 'Pinned Spot'
          : photo.location.split(',').first.trim(),
    );
  }

  Map<String, _MapCluster> _buildClusters(List<PhotoItem> photos) {
    final map = <String, _MapCluster>{};
    for (final p in photos) {
      final info = _coordsFor(p);
      final existing = map[info.city];
      if (existing == null) {
        map[info.city] = _MapCluster(
          city: info.city,
          lat: info.lat,
          lng: info.lng,
          photos: [p],
        );
      } else {
        existing.photos.add(p);
      }
    }
    return map;
  }

  void _resetZoom() {
    _transformCtrl.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final photos = ctrl.activePhotos;
    final clusters = _buildClusters(photos);
    final clusterList = clusters.values.toList()
      ..sort((a, b) => b.photos.length.compareTo(a.photos.length));

    final selectedKey = (_selectedLocationKey != null &&
            clusters.containsKey(_selectedLocationKey))
        ? _selectedLocationKey!
        : (clusterList.isNotEmpty ? clusterList.first.city : null);
    final selectedCluster = selectedKey != null ? clusters[selectedKey] : null;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.lg,
                AppSpacing.pageGutter,
                AppSpacing.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PHOTO ATLAS', style: AppTypography.eyebrow(context)),
                        const SizedBox(height: 6),
                        Text(
                          'Map',
                          style: AppTypography.editorialDisplay(context.inkPrimary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                      border: Border.all(color: context.hairlineColor),
                      boxShadow: AppSpacing.cardShadow(context),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: context.accentColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${clusterList.length} places',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: context.inkPrimary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // City quick-jump pills
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.pageGutter),
              itemCount: clusterList.length,
              separatorBuilder: (ctx, i) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                final c = clusterList[index];
                final active = c.city == selectedKey;
                return ChoiceChip(
                  label: Text('${c.city} (${c.photos.length})'),
                  selected: active,
                  showCheckmark: false,
                  selectedColor: context.accentColor,
                  backgroundColor: context.surfaceColor,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : context.inkSecondary,
                  ),
                  side: BorderSide(
                    color: active ? context.accentColor : context.hairlineColor,
                  ),
                  onSelected: (_) => setState(() => _selectedLocationKey = c.city),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Interactive vector map card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageGutter),
              child: Container(
                decoration: BoxDecoration(
                  color: context.isDark
                      ? const Color(0xFF0C1A30)
                      : const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
                  border: Border.all(color: context.hairlineColor),
                  boxShadow: AppSpacing.cardShadow(context),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    InteractiveViewer(
                      transformationController: _transformCtrl,
                      minScale: 1.0,
                      maxScale: 3.2,
                      boundaryMargin: const EdgeInsets.all(40),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final w = constraints.maxWidth;
                          final h = constraints.maxHeight;
                          return SizedBox(
                            width: w,
                            height: h,
                            child: Stack(
                              children: [
                                CustomPaint(
                                  size: Size(w, h),
                                  painter: _BlueWorldMapPainter(
                                    isDark: context.isDark,
                                  ),
                                ),
                                ...clusterList.map((cluster) {
                                  final pt = _project(cluster.lat, cluster.lng, w, h);
                                  final isSelected = cluster.city == selectedKey;
                                  return Positioned(
                                    left: pt.dx - 24,
                                    top: pt.dy - 46,
                                    child: GestureDetector(
                                      onTap: () => setState(
                                        () => _selectedLocationKey = cluster.city,
                                      ),
                                      child: _MapPinMarker(
                                        cluster: cluster,
                                        selected: isSelected,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    // Top-right reset & compass pill
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Row(
                        children: [
                          _MapFloatButton(
                            icon: Icons.my_location_rounded,
                            tooltip: 'Reset map view',
                            onTap: _resetZoom,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: context.surfaceColor.withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                          border: Border.all(color: context.hairlineColor),
                        ),
                        child: Text(
                          'Pinch to zoom · Tap pins',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: context.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Selected location photo preview card
          if (selectedCluster != null)
            FadeSlideIn(
              key: ValueKey(selectedCluster.city),
              duration: const Duration(milliseconds: 280),
              offsetY: 10,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageGutter,
                  0,
                  AppSpacing.pageGutter,
                  AppSpacing.bottomNavInset - 10,
                ),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: context.hairlineColor),
                    boxShadow: AppSpacing.cardShadow(context),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: context.accentSoftColor,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              Icons.place_rounded,
                              size: 18,
                              color: context.accentColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedCluster.city,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '${selectedCluster.lat.toStringAsFixed(2)}°N, ${selectedCluster.lng.abs().toStringAsFixed(2)}°${selectedCluster.lng >= 0 ? 'E' : 'W'} · ${selectedCluster.photos.length} ${selectedCluster.photos.length == 1 ? 'frame' : 'frames'}',
                                  style: AppTypography.exifMono(
                                    context.inkMuted,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => AppRouter.openPhotoDetail(
                              context,
                              photoIds:
                                  selectedCluster.photos.map((p) => p.id).toList(),
                              initialIndex: 0,
                            ),
                            child: const Text('Open'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: selectedCluster.photos.length,
                          separatorBuilder: (ctx, i) =>
                              const SizedBox(width: AppSpacing.sm),
                          itemBuilder: (context, idx) {
                            final photo = selectedCluster.photos[idx];
                            return PressableScale(
                              onTap: () => AppRouter.openPhotoDetail(
                                context,
                                photoIds: selectedCluster.photos
                                    .map((p) => p.id)
                                    .toList(),
                                initialIndex: idx,
                              ),
                              child: Container(
                                width: 196,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: context.surfaceMutedColor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: context.hairlineColor),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 58,
                                      height: 64,
                                      child: PhotoImage(
                                        photo: photo,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            photo.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(fontSize: 12.5),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            photo.category,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: context.accentColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Projects (lat, lng) focused nicely on Europe / North Africa / East Asia.
  Offset _project(double lat, double lng, double width, double height) {
    // Window covers roughly lng [-24..152], lat [18..64]
    final normX = ((lng + 24) / 176).clamp(0.08, 0.92);
    final normY = (1 - (lat - 18) / 46).clamp(0.14, 0.88);
    return Offset(normX * width, normY * height);
  }
}

class _MapCluster {
  _MapCluster({
    required this.city,
    required this.lat,
    required this.lng,
    required this.photos,
  });

  final String city;
  final double lat;
  final double lng;
  final List<PhotoItem> photos;
}

class _MapPinMarker extends StatelessWidget {
  const _MapPinMarker({
    required this.cluster,
    required this.selected,
  });

  final _MapCluster cluster;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.15 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: selected ? AppColors.royalBlue : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? Colors.white : AppColors.royalBlue,
                width: 2,
              ),
              boxShadow: AppSpacing.accentGlow(alpha: selected ? 0.42 : 0.20),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipOval(
                  child: PhotoImage(photo: cluster.photos.first),
                ),
                if (cluster.photos.length > 1)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.royalBlue,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${cluster.photos.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: 3,
            height: 8,
            decoration: BoxDecoration(
              color: selected ? AppColors.royalBlue : AppColors.royalBlueDeep,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapFloatButton extends StatelessWidget {
  const _MapFloatButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: context.surfaceColor.withValues(alpha: 0.94),
        shape: CircleBorder(side: BorderSide(color: context.hairlineColor)),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 18, color: context.accentColor),
          ),
        ),
      ),
    );
  }
}

/// Crisp blue-and-white stylized vector landmass & graticule painter.
class _BlueWorldMapPainter extends CustomPainter {
  _BlueWorldMapPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle ocean gradient
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF0B192E), Color(0xFF0F2442)]
            : const [Color(0xFFEDF4FF), Color(0xFFDCEBFF)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Subtle coordinate grid lines
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : AppColors.royalBlue)
          .withValues(alpha: isDark ? 0.06 : 0.08)
      ..strokeWidth = 0.8;
    for (int i = 1; i < 6; i++) {
      final x = w * (i / 6);
      final y = h * (i / 6);
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    final landFill = Paint()
      ..color = isDark
          ? const Color(0xFF193256)
          : Colors.white.withValues(alpha: 0.96)
      ..style = PaintingStyle.fill;

    final landStroke = Paint()
      ..color = isDark
          ? AppColors.royalBlueLight.withValues(alpha: 0.25)
          : AppColors.royalBlue.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Stylized Eurasia + Europe + North Africa + Japan shapes inside viewport
    final europe = Path()
      ..moveTo(w * 0.07, h * 0.56)
      ..quadraticBezierTo(w * 0.12, h * 0.34, w * 0.22, h * 0.24)
      ..quadraticBezierTo(w * 0.29, h * 0.10, w * 0.40, h * 0.18)
      ..lineTo(w * 0.72, h * 0.15)
      ..quadraticBezierTo(w * 0.88, h * 0.22, w * 0.86, h * 0.42)
      ..quadraticBezierTo(w * 0.82, h * 0.62, w * 0.70, h * 0.72)
      ..quadraticBezierTo(w * 0.60, h * 0.66, w * 0.50, h * 0.58)
      ..quadraticBezierTo(w * 0.36, h * 0.52, w * 0.26, h * 0.55)
      ..quadraticBezierTo(w * 0.14, h * 0.60, w * 0.07, h * 0.56)
      ..close();

    final northAfrica = Path()
      ..moveTo(w * 0.05, h * 0.68)
      ..quadraticBezierTo(w * 0.16, h * 0.63, w * 0.32, h * 0.69)
      ..quadraticBezierTo(w * 0.40, h * 0.78, w * 0.42, h * 0.98)
      ..lineTo(w * 0.02, h * 0.98)
      ..close();

    final japan = Path()
      ..moveTo(w * 0.89, h * 0.48)
      ..quadraticBezierTo(w * 0.94, h * 0.53, w * 0.91, h * 0.68)
      ..quadraticBezierTo(w * 0.86, h * 0.66, w * 0.89, h * 0.48)
      ..close();

    for (final path in [europe, northAfrica, japan]) {
      canvas.drawPath(path, landFill);
      canvas.drawPath(path, landStroke);
    }

    // Subtle connecting travel arc between featured hubs
    final routePaint = Paint()
      ..color = (isDark ? AppColors.royalBlueLight : AppColors.royalBlue)
          .withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final arc1 = Path()
      ..moveTo(w * 0.09, h * 0.54)
      ..quadraticBezierTo(w * 0.16, h * 0.30, w * 0.22, h * 0.21);
    final arc2 = Path()
      ..moveTo(w * 0.09, h * 0.54)
      ..quadraticBezierTo(w * 0.50, h * 0.14, w * 0.90, h * 0.62);
    canvas.drawPath(arc1, routePaint);
    canvas.drawPath(arc2, routePaint);
  }

  @override
  bool shouldRepaint(covariant _BlueWorldMapPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
