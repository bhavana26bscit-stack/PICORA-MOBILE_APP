import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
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
import 'place_detail_screen.dart';

/// Rich blue-and-white Explore page where users discover places & destinations
/// with live search, category pills, collapsible color/mood filters, sort mode,
/// editorial destination image cards, and detailed Place Information views.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  String _sortBy = 'Top Rated'; // 'Top Rated' | 'Newest' | 'A–Z'
  bool _filtersExpanded = false;

  static const Map<String, IconData> _categoryIcons = {
    'All': Icons.apps_rounded,
    'Dance': Icons.accessibility_new_rounded,
    'Music': Icons.music_note_rounded,
    'Festivals': Icons.celebration_outlined,
    'Clothing': Icons.checkroom_outlined,
    'Paintings': Icons.palette_outlined,
    'Sculptures': Icons.account_balance_outlined,
    'Handicrafts': Icons.handyman_outlined,
    'Architecture': Icons.temple_hindu_outlined,
  };

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applyQuery(PicoraController ctrl, String value) {
    _searchCtrl.text = value;
    _searchCtrl.selection = TextSelection.collapsed(offset: value.length);
    ctrl.setSearchQuery(value);
  }

  void _resetAll(PicoraController ctrl) {
    _searchCtrl.clear();
    setState(() => _selectedCategory = 'All');
    ctrl.clearDiscoverFilters();
  }

  List<PhotoItem> _filteredAndSorted(PicoraController ctrl) {
    var list = ctrl.discoverFilteredPhotos;
    if (_selectedCategory != 'All') {
      list = list
          .where(
            (p) => p.category.toLowerCase() == _selectedCategory.toLowerCase(),
          )
          .toList();
    }
    final sorted = [...list];
    switch (_sortBy) {
      case 'Top Rated':
        sorted.sort(
          (a, b) => PlaceMetadata.forPhoto(b)
              .rating
              .compareTo(PlaceMetadata.forPhoto(a).rating),
        );
      case 'A–Z':
        sorted.sort((a, b) => a.title.compareTo(b.title));
      default:
        sorted.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final tr = context.tr;
    final results = _filteredAndSorted(ctrl);
    final activeExtraCount =
        (ctrl.activeMoodFilter != null ? 1 : 0) +
        (ctrl.activeToneHex != null ? 1 : 0);
    final hasAnyFilter = ctrl.searchQuery.trim().isNotEmpty ||
        _selectedCategory != 'All' ||
        activeExtraCount > 0;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        // Header + Search + Filter Toggle
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: FadeSlideIn(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageGutter,
                  AppSpacing.lg,
                  AppSpacing.pageGutter,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr.exploreEyebrow, style: AppTypography.eyebrow(context)),
                    const SizedBox(height: 6),
                    Text(
                      tr.exploreTitle,
                      style: AppTypography.editorialDisplay(context.inkPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr.exploreSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.inputRadius,
                              ),
                              boxShadow: AppSpacing.cardShadow(context),
                            ),
                            child: TextField(
                              controller: _searchCtrl,
                              onChanged: (v) {
                                ctrl.setSearchQuery(v);
                                setState(() {});
                              },
                              onSubmitted: ctrl.commitRecentSearch,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: tr.exploreSearchHint,
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: context.accentColor,
                                ),
                                suffixIcon: _searchCtrl.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 19,
                                        ),
                                        onPressed: () {
                                          _applyQuery(ctrl, '');
                                          setState(() {});
                                        },
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Tooltip(
                          message: 'Tone & mood filters',
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.inputRadius,
                              ),
                              boxShadow: _filtersExpanded || activeExtraCount > 0
                                  ? AppSpacing.accentGlow(alpha: 0.25)
                                  : AppSpacing.cardShadow(context),
                            ),
                            child: Material(
                              color: _filtersExpanded || activeExtraCount > 0
                                  ? context.accentColor
                                  : context.surfaceColor,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.inputRadius,
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.inputRadius,
                                ),
                                onTap: () => setState(
                                  () => _filtersExpanded = !_filtersExpanded,
                                ),
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.inputRadius,
                                    ),
                                    border: Border.all(
                                      color: _filtersExpanded ||
                                              activeExtraCount > 0
                                          ? context.accentColor
                                          : context.hairlineColor,
                                    ),
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Icon(
                                        Icons.tune_rounded,
                                        size: 20,
                                        color: _filtersExpanded ||
                                                activeExtraCount > 0
                                            ? Colors.white
                                            : context.inkPrimary,
                                      ),
                                      if (activeExtraCount > 0)
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: Container(
                                            width: 14,
                                            height: 14,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Text(
                                                '$activeExtraCount',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800,
                                                  color: context.accentColor,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Category filter chips
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageGutter,
                ),
                itemCount: AppConstants.photoCategories.length,
                separatorBuilder: (ctx, i) => const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final cat = AppConstants.photoCategories[index];
                  final selected = _selectedCategory == cat;
                  return ChoiceChip(
                    avatar: Icon(
                      _categoryIcons[cat] ?? Icons.place_outlined,
                      size: 16,
                      color: selected ? Colors.white : context.accentColor,
                    ),
                    label: Text(tr.categoryLabel(cat)),
                    selected: selected,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : context.inkPrimary,
                    ),
                    selectedColor: context.accentColor,
                    backgroundColor: context.surfaceColor,
                    side: BorderSide(
                      color: selected
                          ? context.accentColor
                          : context.hairlineColor,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
          ),
        ),
        // Collapsible advanced Tone & Mood filters card
        SliverToBoxAdapter(
          child: AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: !_filtersExpanded
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageGutter,
                      AppSpacing.xs,
                      AppSpacing.pageGutter,
                      AppSpacing.sm,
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
                          Text(
                            tr.colorTone,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: AppColors.tonePalette.map((color) {
                              final hex = color.toARGB32();
                              final selected = ctrl.activeToneHex == hex;
                              return GestureDetector(
                                onTap: () => ctrl.toggleToneFilter(hex),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? context.inkPrimary
                                          : Colors.white.withValues(alpha: 0.7),
                                      width: selected ? 3 : 2,
                                    ),
                                  ),
                                  child: selected
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            tr.moodAndLight,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: AppConstants.moodTags.map((mood) {
                              final selected = ctrl.activeMoodFilter == mood;
                              return FilterChip(
                                label: Text(mood),
                                selected: selected,
                                showCheckmark: false,
                                selectedColor: context.accentColor,
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.white
                                      : context.inkSecondary,
                                ),
                                side: BorderSide(
                                  color: selected
                                      ? context.accentColor
                                      : context.hairlineColor,
                                ),
                                backgroundColor: context.surfaceMutedColor,
                                onSelected: (_) => ctrl.toggleMoodFilter(mood),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
        // Recent searches when idle
        if (ctrl.recentSearches.isNotEmpty && !hasAnyFilter && !_filtersExpanded)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.xs,
                AppSpacing.pageGutter,
                AppSpacing.xs,
              ),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    tr.trending,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: context.inkMuted,
                        ),
                  ),
                  ...ctrl.recentSearches.map(
                    (item) => InputChip(
                      label: Text(item, style: const TextStyle(fontSize: 11.5)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        _applyQuery(ctrl, item);
                        setState(() {});
                      },
                      onDeleted: () => ctrl.removeRecentSearch(item),
                    ),
                  ),
                ],
              ),
            ),
          ),
        // Results header + Sort dropdown pill
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageGutter,
              AppSpacing.md,
              AppSpacing.pageGutter,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hasAnyFilter
                        ? tr.destinationsFound(results.length)
                        : tr.destinationsAndPlaces,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (hasAnyFilter)
                  TextButton(
                    onPressed: () => _resetAll(ctrl),
                    child: Text(tr.clear),
                  ),
                PopupMenuButton<String>(
                  initialValue: _sortBy,
                  onSelected: (v) => setState(() => _sortBy = v),
                  itemBuilder: (ctx) => [
                    PopupMenuItem(value: 'Top Rated', child: Text(tr.sortTopRated)),
                    PopupMenuItem(value: 'Newest', child: Text(tr.sortNewest)),
                    PopupMenuItem(value: 'A–Z', child: Text(tr.sortName)),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                      border: Border.all(color: context.hairlineColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.swap_vert_rounded,
                          size: 15,
                          color: context.accentColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _sortBy,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: context.inkPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Attractive destination image cards list
        if (results.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.travel_explore_rounded,
              title: tr.noMatchingDestinations,
              message: tr.exploreSubtitle,
              actionLabel: tr.resetFilters,
              onAction: () => _resetAll(ctrl),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageGutter,
              AppSpacing.xxs,
              AppSpacing.pageGutter,
              AppSpacing.bottomNavInset,
            ),
            sliver: SliverList.separated(
              itemCount: results.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final photo = results[index];
                final meta = PlaceMetadata.forPhoto(photo);
                return FadeSlideIn(
                  delay: Duration(milliseconds: index.clamp(0, 4) * 45),
                  offsetY: 14,
                  child: _DestinationCard(
                    photo: photo,
                    meta: meta,
                    onTap: () => AppRouter.openPlaceDetail(context, photo.id),
                    onFavoriteTap: () => ctrl.toggleFavorite(photo.id),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({
    required this.photo,
    required this.meta,
    required this.onTap,
    required this.onFavoriteTap,
  });

  final PhotoItem photo;
  final PlaceMetadata meta;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      scaleFactor: 0.985,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
          border: Border.all(color: context.hairlineColor),
          boxShadow: AppSpacing.cardShadow(context),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full-bleed destination photograph
            SizedBox(
              height: 204,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'place-${photo.id}',
                    child: PhotoImage(photo: photo),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.14),
                          Colors.transparent,
                          AppColors.navyShadow.withValues(alpha: 0.56),
                        ],
                        stops: const [0.0, 0.50, 1.0],
                      ),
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
                        color: AppColors.royalBlue.withValues(alpha: 0.92),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.pillRadius),
                      ),
                      child: Text(
                        photo.category.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.94),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          onFavoriteTap();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: PicoraAnimatedIconToggle(
                            active: photo.isFavorite,
                            activeIcon: Icons.favorite_rounded,
                            inactiveIcon: Icons.favorite_border_rounded,
                            size: 17,
                            activeColor: AppColors.royalBlue,
                            inactiveColor: AppColors.lightInkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    bottom: 12,
                    right: 14,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.94),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.pillRadius),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 13.5,
                                  color: AppColors.amber,
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    '${meta.rating} (${meta.reviews})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.lightInk,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.pillRadius),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.wb_twilight_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    meta.lightWindow,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Destination details footer
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              photo.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: context.accentColor,
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    photo.location,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: context.accentSoftColor,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.pillRadius),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              context.tr.details,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: context.accentColor,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: context.accentColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    photo.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
