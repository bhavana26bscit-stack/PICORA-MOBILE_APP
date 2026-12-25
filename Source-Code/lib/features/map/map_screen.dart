import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/photo_image.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';
import '../discover/place_detail_screen.dart';

enum _MapStyle { clean, street, dark }

/// Real interactive map powered by flutter_map + OpenStreetMap/CARTO tiles
/// with custom photo markers, zoom controls, live GPS current-location lookup
/// via geolocator, map style switcher, distance calculation, and destination details.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final _mapController = MapController();
  final _distance = const Distance();

  String? _selectedCity;
  _MapStyle? _manualStyle;
  LatLng? _currentLocation;
  double _currentAccuracy = 120;
  bool _locating = false;
  double _currentZoom = 2.6;
  bool _tileOffline = false;
  int _tileErrorCount = 0;
  int _tileLayerVersion = 0;

  // Real-world GPS coordinates for bundled destinations.
  static const Map<String, ({double lat, double lng, String city})> _knownCoords = {
    'santorini': (lat: 36.4618, lng: 25.3753, city: 'Santorini'),
    'oia': (lat: 36.4618, lng: 25.3753, city: 'Santorini'),
    'dolomites': (lat: 46.6004, lng: 11.7241, city: 'Dolomites'),
    'seceda': (lat: 46.6004, lng: 11.7241, city: 'Dolomites'),
    'positano': (lat: 40.6281, lng: 14.4850, city: 'Positano'),
    'amalfi': (lat: 40.6281, lng: 14.4850, city: 'Positano'),
    'nazaré': (lat: 39.6012, lng: -9.0706, city: 'Nazaré'),
    'nazare': (lat: 39.6012, lng: -9.0706, city: 'Nazaré'),
    'lisbon': (lat: 38.7223, lng: -9.1393, city: 'Lisbon'),
    'alfama': (lat: 38.7117, lng: -9.1303, city: 'Lisbon'),
    'marrakech': (lat: 31.6295, lng: -7.9811, city: 'Marrakech'),
    'copenhagen': (lat: 55.6761, lng: 12.5683, city: 'Copenhagen'),
    'kyoto': (lat: 35.0116, lng: 135.7681, city: 'Kyoto'),
    'gion': (lat: 35.0037, lng: 135.7785, city: 'Kyoto'),
    'tokyo': (lat: 35.6762, lng: 139.6503, city: 'Tokyo'),
    'paris': (lat: 48.8566, lng: 2.3522, city: 'Paris'),
    'seine': (lat: 48.8566, lng: 2.3522, city: 'Paris'),
    'london': (lat: 51.5072, lng: -0.1276, city: 'London'),
    'new york': (lat: 40.7128, lng: -74.0060, city: 'New York'),
  };

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  _MapStyle _effectiveStyle(BuildContext context) =>
      _manualStyle ?? (context.isDark ? _MapStyle.dark : _MapStyle.clean);

  String _tileUrlFor(_MapStyle style) => switch (style) {
        _MapStyle.clean =>
          'https://basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
        _MapStyle.street => 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        _MapStyle.dark =>
          'https://basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
      };

  String _styleLabel(BuildContext context, _MapStyle style) => switch (style) {
        _MapStyle.clean => context.tr.mapClean,
        _MapStyle.street => context.tr.mapStreet,
        _MapStyle.dark => context.tr.mapDark,
      };

  ({double lat, double lng, String city}) _coordsFor(PhotoItem photo) {
    final lower = photo.location.toLowerCase();
    for (final entry in _knownCoords.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    final hash = photo.location.hashCode.abs();
    return (
      lat: 20.0 + (hash % 36),
      lng: -12.0 + ((hash ~/ 37) % 140),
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
          point: LatLng(info.lat, info.lng),
          photos: [p],
        );
      } else {
        existing.photos.add(p);
      }
    }
    return map;
  }

  void _animatedMove(LatLng target, double zoom) {
    final camera = _mapController.camera;
    final latTween = Tween<double>(
      begin: camera.center.latitude,
      end: target.latitude,
    );
    final lngTween = Tween<double>(
      begin: camera.center.longitude,
      end: target.longitude,
    );
    final zoomTween = Tween<double>(begin: camera.zoom, end: zoom);

    final animCtrl = AnimationController(
      duration: const Duration(milliseconds: 520),
      vsync: this,
    );
    final animation = CurvedAnimation(
      parent: animCtrl,
      curve: Curves.easeOutCubic,
    );

    animCtrl.addListener(() {
      _mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
    });
    animCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        animCtrl.dispose();
      }
    });
    animCtrl.forward();
  }

  void _zoomIn() {
    HapticFeedback.selectionClick();
    final targetZoom = (_mapController.camera.zoom + 1.0).clamp(2.0, 18.0);
    _animatedMove(_mapController.camera.center, targetZoom);
  }

  void _zoomOut() {
    HapticFeedback.selectionClick();
    final targetZoom = (_mapController.camera.zoom - 1.0).clamp(2.0, 18.0);
    _animatedMove(_mapController.camera.center, targetZoom);
  }

  void _fitAllMarkers(List<_MapCluster> clusters) {
    HapticFeedback.selectionClick();
    if (clusters.isEmpty) return;
    final points = [
      ...clusters.map((c) => c.point),
      ?_currentLocation,
    ];
    if (points.length == 1) {
      _animatedMove(points.first, 10.0);
      return;
    }
    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.all(64),
        maxZoom: 12,
      ),
    );
  }

  void _focusCluster(_MapCluster cluster) {
    HapticFeedback.selectionClick();
    setState(() => _selectedCity = cluster.city);
    _animatedMove(cluster.point, 5.8);
  }

  void _cycleMapStyle(BuildContext context) {
    HapticFeedback.selectionClick();
    final current = _effectiveStyle(context);
    final next = switch (current) {
      _MapStyle.clean => _MapStyle.street,
      _MapStyle.street => _MapStyle.dark,
      _MapStyle.dark => _MapStyle.clean,
    };
    setState(() => _manualStyle = next);
  }

  Future<void> _locateMe() async {
    if (_locating) return;
    HapticFeedback.lightImpact();

    final ctrl = context.read<PicoraController>();
    if (!ctrl.locationEnabled) {
      _showToast(context.tr.locationDisabledInSettings);
      return;
    }

    setState(() => _locating = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showToast(mounted ? context.tr.locationGpsOff : 'Turn on GPS to locate you.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showToast(mounted ? context.tr.locationPermissionDenied : 'Location permission denied.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showToast(
          mounted
              ? context.tr.locationPermissionPermanent
              : 'Enable location permission in system settings.',
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted) return;

      final point = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _currentLocation = point;
        _currentAccuracy = pos.accuracy.clamp(25.0, 2500.0);
      });
      _animatedMove(point, 12.5);
      _showToast(
        'Centered on your location (${pos.latitude.toStringAsFixed(3)}°, ${pos.longitude.toStringAsFixed(3)}°)',
      );
    } catch (_) {
      if (!mounted) return;
      _showToast(context.tr.locationUnavailable);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _handleTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    _tileErrorCount++;
    if (_tileErrorCount >= 3 && !_tileOffline && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_tileOffline) {
          setState(() => _tileOffline = true);
        }
      });
    }
  }

  void _retryMapTiles() {
    HapticFeedback.lightImpact();
    setState(() {
      _tileOffline = false;
      _tileErrorCount = 0;
      _tileLayerVersion++;
    });
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatDistance(LatLng from, LatLng to) {
    final km = _distance.as(LengthUnit.Kilometer, from, to);
    if (km < 1) return '< 1 km away';
    if (km >= 1000) return '${(km / 1000).toStringAsFixed(1)}k km away';
    return '${km.round()} km away';
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final photos = ctrl.activePhotos;
    final clusters = _buildClusters(photos);
    final clusterList = clusters.values.toList()
      ..sort((a, b) => b.photos.length.compareTo(a.photos.length));

    final selectedKey = (_selectedCity != null && clusters.containsKey(_selectedCity))
        ? _selectedCity!
        : (clusterList.isNotEmpty ? clusterList.first.city : null);
    final selectedCluster = selectedKey != null ? clusters[selectedKey] : null;
    final style = _effectiveStyle(context);

    // Subtle route polyline linking destination clusters
    final routePoints = clusterList.map((c) => c.point).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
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
                        Text(context.tr.mapEyebrow, style: AppTypography.eyebrow(context)),
                        const SizedBox(height: 4),
                        Text(
                          context.tr.mapTitle,
                          style: AppTypography.editorialDisplay(context.inkPrimary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: context.tr.globalSearchTitle,
                    onPressed: () => AppRouter.openGlobalSearch(context),
                    icon: Icon(
                      Icons.search_rounded,
                      color: context.accentColor,
                    ),
                  ),
                  const SizedBox(width: 4),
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
                          context.tr.placesCount(clusterList.length),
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
          // City jump chips
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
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
                  onSelected: (_) => _focusCluster(c),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Real Interactive FlutterMap
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageGutter),
              child: Container(
                decoration: BoxDecoration(
                  color: style == _MapStyle.dark
                      ? const Color(0xFF0C1A30)
                      : const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
                  border: Border.all(color: context.hairlineColor),
                  boxShadow: AppSpacing.cardShadow(context),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: const LatLng(38.0, 18.0),
                        initialZoom: 2.5,
                        minZoom: 2.0,
                        maxZoom: 18.0,
                        onPositionChanged: (camera, hasGesture) {
                          if ((camera.zoom - _currentZoom).abs() > 0.2 && mounted) {
                            setState(() => _currentZoom = camera.zoom);
                          }
                        },
                      ),
                      children: [
                        TileLayer(
                          key: ValueKey('${style.name}_$_tileLayerVersion'),
                          urlTemplate: _tileUrlFor(style),
                          userAgentPackageName: 'com.picora.picora',
                          maxZoom: 19,
                          evictErrorTileStrategy:
                              EvictErrorTileStrategy.notVisibleRespectMargin,
                          errorTileCallback: _handleTileError,
                        ),
                        if (routePoints.length > 1)
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: routePoints,
                                color: AppColors.royalBlue
                                    .withValues(alpha: style == _MapStyle.dark ? 0.50 : 0.35),
                                strokeWidth: 2.0,
                                pattern: const StrokePattern.dotted(
                                  spacingFactor: 2.2,
                                ),
                              ),
                            ],
                          ),
                        if (_currentLocation != null)
                          CircleLayer(
                            circles: [
                              CircleMarker(
                                point: _currentLocation!,
                                radius: _currentAccuracy,
                                useRadiusInMeter: true,
                                color: AppColors.royalBlue.withValues(alpha: 0.14),
                                borderColor:
                                    AppColors.royalBlue.withValues(alpha: 0.45),
                                borderStrokeWidth: 1.5,
                              ),
                            ],
                          ),
                        MarkerLayer(
                          markers: [
                            ...clusterList.map((cluster) {
                              final selected = cluster.city == selectedKey;
                              return Marker(
                                point: cluster.point,
                                width: selected ? 60 : 52,
                                height: selected ? 66 : 58,
                                alignment: Alignment.topCenter,
                                child: GestureDetector(
                                  onTap: () => _focusCluster(cluster),
                                  child: _MapPinMarker(
                                    cluster: cluster,
                                    selected: selected,
                                  ),
                                ),
                              );
                            }),
                            if (_currentLocation != null)
                              Marker(
                                point: _currentLocation!,
                                width: 28,
                                height: 28,
                                child: const _UserLocationDot(),
                              ),
                          ],
                        ),
                      ],
                    ),
                    // Top-left map style pill & zoom indicator
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => _cycleMapStyle(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: context.surfaceColor.withValues(alpha: 0.94),
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.pillRadius),
                                border: Border.all(color: context.hairlineColor),
                                boxShadow: AppSpacing.cardShadow(context),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.layers_outlined,
                                    size: 15,
                                    color: context.accentColor,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    _styleLabel(context, style),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: context.inkPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: context.surfaceColor.withValues(alpha: 0.90),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.pillRadius),
                              border: Border.all(color: context.hairlineColor),
                            ),
                            child: Text(
                              '${_currentZoom.toStringAsFixed(1)}×',
                              style: AppTypography.exifMono(
                                context.inkSecondary,
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Right-side Zoom & Current Location control stack
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Column(
                        children: [
                          _MapControlPill(
                            children: [
                              _MapIconBtn(
                                icon: Icons.add_rounded,
                                tooltip: context.tr.zoomIn,
                                onTap: _zoomIn,
                              ),
                              const Divider(height: 1),
                              _MapIconBtn(
                                icon: Icons.remove_rounded,
                                tooltip: context.tr.zoomOut,
                                onTap: _zoomOut,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _MapControlPill(
                            children: [
                              _MapIconBtn(
                                icon: Icons.fit_screen_rounded,
                                tooltip: context.tr.showAllDestinations,
                                onTap: () => _fitAllMarkers(clusterList),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _MapControlPill(
                            highlighted: _currentLocation != null,
                            children: [
                              _MapIconBtn(
                                icon: _locating
                                    ? Icons.hourglass_top_rounded
                                    : Icons.my_location_rounded,
                                tooltip: context.tr.currentLocation,
                                color: _currentLocation != null
                                    ? Colors.white
                                    : context.accentColor,
                                onTap: _locateMe,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Offline / network failure banner with Retry action
                    if (_tileOffline)
                      Positioned(
                        left: 10,
                        right: 10,
                        bottom: 34,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: context.surfaceColor.withValues(alpha: 0.96),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.amber.withValues(alpha: 0.45),
                            ),
                            boxShadow: AppSpacing.cardShadow(context),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.wifi_off_rounded,
                                size: 16,
                                color: AppColors.amber,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  context.tr.offlineMapBanner,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: context.inkPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: _retryMapTiles,
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(context.tr.retryLabel),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Empty atlas overlay when no destinations exist
                    if (clusterList.isEmpty)
                      Positioned.fill(
                        child: ColoredBox(
                          color: context.surfaceColor.withValues(alpha: 0.92),
                          child: EmptyState(
                            icon: Icons.map_outlined,
                            title: context.tr.mapEmptyTitle,
                            message: context.tr.mapEmptyMessage,
                          ),
                        ),
                      ),
                    // OpenStreetMap attribution chip
                    Positioned(
                      left: 10,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: context.surfaceColor.withValues(alpha: 0.80),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          style == _MapStyle.street
                              ? '© OpenStreetMap'
                              : '© CARTO · © OpenStreetMap',
                          style: TextStyle(
                            fontSize: 9,
                            color: context.inkMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Selected destination details card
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
                child: _DestinationDetailSheet(
                  cluster: selectedCluster,
                  distanceText: _currentLocation != null
                      ? _formatDistance(_currentLocation!, selectedCluster.point)
                      : null,
                  onOpenPlace: (photo) =>
                      AppRouter.openPlaceDetail(context, photo.id),
                  onFavoriteTap: (photo) => ctrl.toggleFavorite(photo.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DestinationDetailSheet extends StatelessWidget {
  const _DestinationDetailSheet({
    required this.cluster,
    required this.distanceText,
    required this.onOpenPlace,
    required this.onFavoriteTap,
  });

  final _MapCluster cluster;
  final String? distanceText;
  final ValueChanged<PhotoItem> onOpenPlace;
  final ValueChanged<PhotoItem> onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final primary = cluster.photos.first;
    final meta = PlaceMetadata.forPhoto(primary);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: context.hairlineColor),
        boxShadow: AppSpacing.cardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SizedBox(
                width: 62,
                height: 62,
                child: PhotoImage(
                  photo: primary,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            cluster.city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: AppColors.amber,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${meta.rating}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${primary.title} · ${cluster.photos.length} ${cluster.photos.length == 1 ? 'photo' : 'photos'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          Icons.wb_twilight_rounded,
                          size: 12,
                          color: context.accentColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            distanceText != null
                                ? '${meta.lightWindow} · $distanceText'
                                : '${meta.lightWindow} · ${meta.bestTime}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: context.accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${cluster.point.latitude.toStringAsFixed(3)}°N, ${cluster.point.longitude.abs().toStringAsFixed(3)}°${cluster.point.longitude >= 0 ? 'E' : 'W'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.exifMono(context.inkMuted, fontSize: 10.5),
                ),
              ),
              IconButton(
                tooltip: primary.isFavorite ? 'Remove favorite' : 'Save place',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  primary.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 19,
                  color: primary.isFavorite
                      ? context.accentColor
                      : context.inkSecondary,
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onFavoriteTap(primary);
                },
              ),
              const SizedBox(width: 4),
              FilledButton.icon(
                onPressed: () => onOpenPlace(primary),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                label: Text(context.tr.details),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapCluster {
  _MapCluster({
    required this.city,
    required this.point,
    required this.photos,
  });

  final String city;
  final LatLng point;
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
      scale: selected ? 1.12 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color: selected ? AppColors.royalBlue : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? Colors.white : AppColors.royalBlue,
                width: 2.2,
              ),
              boxShadow: AppSpacing.accentGlow(alpha: selected ? 0.44 : 0.24),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipOval(child: PhotoImage(photo: cluster.photos.first)),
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
            height: 9,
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

class _UserLocationDot extends StatelessWidget {
  const _UserLocationDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.royalBlue.withValues(alpha: 0.22),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.royalBlue,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: AppSpacing.accentGlow(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}

class _MapControlPill extends StatelessWidget {
  const _MapControlPill({
    required this.children,
    this.highlighted = false,
  });

  final List<Widget> children;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      decoration: BoxDecoration(
        color: highlighted
            ? context.accentColor
            : context.surfaceColor.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted ? context.accentColor : context.hairlineColor,
        ),
        boxShadow: highlighted
            ? AppSpacing.accentGlow(alpha: 0.28)
            : AppSpacing.cardShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class _MapIconBtn extends StatelessWidget {
  const _MapIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 38,
          child: Icon(
            icon,
            size: 19,
            color: color ?? context.inkPrimary,
          ),
        ),
      ),
    );
  }
}
