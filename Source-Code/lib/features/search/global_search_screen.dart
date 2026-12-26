import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/photo_image.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/services/global_search_service.dart';
import '../../state/picora_controller.dart';
import '../discover/place_detail_screen.dart';

enum _SearchScope { all, destinations, categories, albums }

/// Dedicated global search page allowing instant relevance-ranked search across
/// destinations, categories, places, stories, and collections with real imagery.
class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    super.key,
    this.initialQuery = '',
  });

  final String initialQuery;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  late final TextEditingController _searchCtrl;
  final _focusNode = FocusNode();
  _SearchScope _scope = _SearchScope.all;

  static const List<String> _popularQueries = [
    'Bharatanatyam',
    'Thanjavur',
    'Nataraja',
    'Taj Mahal',
    'Ajanta',
    'Sitar',
    'Pongal',
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _setQuery(String value, {bool commit = false}) {
    _searchCtrl.text = value;
    _searchCtrl.selection = TextSelection.collapsed(offset: value.length);
    if (commit && value.trim().isNotEmpty) {
      context.read<PicoraController>().commitRecentSearch(value);
    }
    setState(() {});
  }

  void _clearQuery() {
    _searchCtrl.clear();
    setState(() => _scope = _SearchScope.all);
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final tr = context.tr;
    final query = _searchCtrl.text.trim();
    final photos = ctrl.activePhotos;
    final albums = ctrl.albums;

    final results = GlobalSearchService.search(
      query: query,
      photos: photos,
      albums: albums,
      tr: tr,
    );
    final browseCats = GlobalSearchService.browseCategories(photos, tr);
    final trending = [...photos]
      ..sort(
        (a, b) => PlaceMetadata.forPhoto(b)
            .rating
            .compareTo(PlaceMetadata.forPhoto(a).rating),
      );

    final showCategories = _scope == _SearchScope.all ||
        _scope == _SearchScope.categories;
    final showDestinations = _scope == _SearchScope.all ||
        _scope == _SearchScope.destinations;
    final showAlbums = _scope == _SearchScope.all ||
        _scope == _SearchScope.albums;

    final scopedCount = (showDestinations ? results.destinations.length : 0) +
        (showCategories ? results.categories.length : 0) +
        (showAlbums ? results.albums.length : 0);

    return Scaffold(
      backgroundColor: context.canvasColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Pinned Search Header
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.pageGutter,
                AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                border: Border(
                  bottom: BorderSide(color: context.hairlineColor),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navyShadow.withValues(
                      alpha: context.isDark ? 0.25 : 0.04,
                    ),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: context.inkPrimary,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          focusNode: _focusNode,
                          autofocus: widget.initialQuery.isEmpty,
                          textInputAction: TextInputAction.search,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (value) {
                            if (value.trim().isNotEmpty) {
                              ctrl.commitRecentSearch(value);
                            }
                          },
                          decoration: InputDecoration(
                            hintText: tr.globalSearchHint,
                            filled: true,
                            fillColor: context.surfaceMutedColor,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: context.accentColor,
                              size: 21,
                            ),
                            suffixIcon: query.isNotEmpty
                                ? IconButton(
                                    tooltip: tr.clearSearch,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 19,
                                    ),
                                    onPressed: _clearQuery,
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.inputRadius),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.inputRadius),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.inputRadius),
                              borderSide: BorderSide(
                                color: context.accentColor,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (query.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(left: 4),
                        children: [
                          _ScopeChip(
                            label: '${tr.searchScopeAll} (${results.totalCount})',
                            selected: _scope == _SearchScope.all,
                            onTap: () =>
                                setState(() => _scope = _SearchScope.all),
                          ),
                          const SizedBox(width: 6),
                          _ScopeChip(
                            label:
                                '${tr.searchScopeDestinations} (${results.destinations.length})',
                            selected: _scope == _SearchScope.destinations,
                            onTap: () => setState(
                              () => _scope = _SearchScope.destinations,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _ScopeChip(
                            label:
                                '${tr.searchScopeCategories} (${results.categories.length})',
                            selected: _scope == _SearchScope.categories,
                            onTap: () => setState(
                              () => _scope = _SearchScope.categories,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _ScopeChip(
                            label:
                                '${tr.searchScopeAlbums} (${results.albums.length})',
                            selected: _scope == _SearchScope.albums,
                            onTap: () =>
                                setState(() => _scope = _SearchScope.albums),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Body
            Expanded(
              child: query.isEmpty
                  ? _buildIdleDiscovery(
                      context,
                      ctrl,
                      tr,
                      browseCats,
                      trending.take(6).toList(),
                    )
                  : scopedCount == 0
                      ? _buildEmptyState(context, tr, query)
                      : _buildResultsList(
                          context,
                          ctrl,
                          tr,
                          results,
                          showCategories: showCategories,
                          showDestinations: showDestinations,
                          showAlbums: showAlbums,
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdleDiscovery(
    BuildContext context,
    PicoraController ctrl,
    AppLocalizations tr,
    List<SearchCategoryMatch> browseCats,
    List trending,
  ) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageGutter,
        AppSpacing.lg,
        AppSpacing.pageGutter,
        AppSpacing.xxl,
      ),
      children: [
        if (ctrl.recentSearches.isNotEmpty) ...[
          FadeSlideIn(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    tr.recentSearches,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const Icon(Icons.history_rounded, size: 17),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ctrl.recentSearches
                .map(
                  (item) => InputChip(
                    label: Text(item),
                    avatar: Icon(
                      Icons.history_rounded,
                      size: 15,
                      color: context.accentColor,
                    ),
                    backgroundColor: context.surfaceColor,
                    side: BorderSide(color: context.hairlineColor),
                    onPressed: () => _setQuery(item, commit: true),
                    onDeleted: () => ctrl.removeRecentSearch(item),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        // Popular search keywords
        Text(
          tr.popularSearches,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _popularQueries
              .map(
                (item) => ActionChip(
                  avatar: Icon(
                    Icons.trending_up_rounded,
                    size: 15,
                    color: context.accentColor,
                  ),
                  label: Text(item),
                  backgroundColor: context.surfaceColor,
                  side: BorderSide(color: context.hairlineColor),
                  onPressed: () => _setQuery(item, commit: true),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: AppSpacing.xl),
        // Visual Browse Categories grid with real photography
        Text(
          tr.browseCategories,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: browseCats.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 2.05,
          ),
          itemBuilder: (context, index) {
            final cat = browseCats[index];
            return _CategoryVisualCard(
              match: cat,
              placesLabel: tr.placesCount(cat.count),
              onTap: () => _setQuery(cat.key, commit: true),
            );
          },
        ),
        const SizedBox(height: AppSpacing.xl),
        // Trending destinations with real photography
        Text(
          tr.trendingDestinations,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        ...List.generate(trending.length, (i) {
          final photo = trending[i];
          final meta = PlaceMetadata.forPhoto(photo);
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _CompactDestinationRow(
              match: SearchDestinationMatch(
                photo: photo,
                meta: meta,
                score: 0,
                matchedField: '',
              ),
              matchedLabel: null,
              onTap: () {
                ctrl.commitRecentSearch(photo.location.split(',').first.trim());
                AppRouter.openPlaceDetail(context, photo.id);
              },
              onFavoriteTap: () => ctrl.toggleFavorite(photo.id),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildResultsList(
    BuildContext context,
    PicoraController ctrl,
    AppLocalizations tr,
    GlobalSearchResults results, {
    required bool showCategories,
    required bool showDestinations,
    required bool showAlbums,
  }) {
    final total = (showDestinations ? results.destinations.length : 0) +
        (showCategories ? results.categories.length : 0) +
        (showAlbums ? results.albums.length : 0);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageGutter,
        AppSpacing.md,
        AppSpacing.pageGutter,
        AppSpacing.xxl,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(
            '${tr.searchResultsCount(total)} · "${results.query}"',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: context.inkMuted,
                ),
          ),
        ),
        if (showCategories && results.categories.isNotEmpty) ...[
          Text(
            tr.matchingCategories,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: results.categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 2.05,
            ),
            itemBuilder: (context, index) {
              final cat = results.categories[index];
              return _CategoryVisualCard(
                match: cat,
                placesLabel: tr.placesCount(cat.count),
                onTap: () => setState(() => _scope = _SearchScope.destinations),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        if (showDestinations && results.destinations.isNotEmpty) ...[
          Text(
            tr.matchingPlaces,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          ...results.destinations.map(
            (match) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _CompactDestinationRow(
                match: match,
                matchedLabel: match.matchedField.isEmpty
                    ? null
                    : tr.matchedIn(match.matchedField),
                onTap: () {
                  ctrl.commitRecentSearch(results.query);
                  AppRouter.openPlaceDetail(context, match.photo.id);
                },
                onFavoriteTap: () => ctrl.toggleFavorite(match.photo.id),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (showAlbums && results.albums.isNotEmpty) ...[
          Text(
            tr.matchingAlbums,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          ...results.albums.map(
            (match) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _AlbumResultTile(
                match: match,
                placesLabel: tr.placesCount(match.count),
                onTap: () {
                  ctrl.commitRecentSearch(results.query);
                  AppRouter.openAlbumDetail(
                    context,
                    title: match.album.title,
                    albumId: match.album.id,
                    album: match.album,
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    AppLocalizations tr,
    String query,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
            border: Border.all(color: context.hairlineColor),
            boxShadow: AppSpacing.cardShadow(context),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: context.accentSoftColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.search_off_rounded,
                  size: 32,
                  color: context.accentColor,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                tr.noSearchResults,
                textAlign: TextAlign.center,
                style: AppTypography.editorialHeadline(context.inkPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                tr.noSearchResultsMsg(query),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: _clearQuery,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(tr.clearSearch),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      selectedColor: context.accentColor,
      backgroundColor: context.surfaceMutedColor,
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : context.inkSecondary,
      ),
      side: BorderSide(
        color: selected ? context.accentColor : context.hairlineColor,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _CategoryVisualCard extends StatelessWidget {
  const _CategoryVisualCard({
    required this.match,
    required this.placesLabel,
    required this.onTap,
  });

  final SearchCategoryMatch match;
  final String placesLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      scaleFactor: 0.97,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (match.coverPhoto != null)
              PhotoImage(photo: match.coverPhoto!)
            else
              DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.brandGradient),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.navyShadow.withValues(alpha: 0.25),
                    AppColors.navyShadow.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    match.localizedLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    placesLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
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

class _CompactDestinationRow extends StatelessWidget {
  const _CompactDestinationRow({
    required this.match,
    required this.matchedLabel,
    required this.onTap,
    required this.onFavoriteTap,
  });

  final SearchDestinationMatch match;
  final String? matchedLabel;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final photo = match.photo;
    final meta = match.meta;
    final tr = context.tr;

    return PressableScale(
      scaleFactor: 0.985,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.hairlineColor),
          boxShadow: AppSpacing.cardShadow(context),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 84,
              height: 84,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PhotoImage(photo: photo),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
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
                              size: 11,
                              color: AppColors.amber,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${meta.rating}',
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.lightInk,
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.accentSoftColor,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.pillRadius),
                          ),
                          child: Text(
                            tr.categoryLabel(photo.category).toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: context.accentColor,
                            ),
                          ),
                        ),
                      ),
                      if (matchedLabel != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '· $matchedLabel',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: context.inkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    photo.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: context.inkMuted,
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
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.wb_twilight_rounded,
                        size: 12.5,
                        color: context.accentColor,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${meta.lightWindow} · ${meta.bestTime}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: context.inkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: photo.isFavorite ? tr.removeBookmark : tr.navSaved,
              icon: Icon(
                photo.isFavorite
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                size: 20,
                color: photo.isFavorite
                    ? context.accentColor
                    : context.inkMuted,
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                onFavoriteTap();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AlbumResultTile extends StatelessWidget {
  const _AlbumResultTile({
    required this.match,
    required this.placesLabel,
    required this.onTap,
  });

  final SearchAlbumMatch match;
  final String placesLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Color(match.album.accentHex);
    return PressableScale(
      scaleFactor: 0.985,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.hairlineColor),
          boxShadow: AppSpacing.cardShadow(context),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: match.coverPhoto != null
                    ? PhotoImage(photo: match.coverPhoto!)
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                        ),
                        child: Icon(
                          Icons.collections_outlined,
                          color: accent,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          match.album.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    match.album.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    placesLabel,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: context.accentColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.inkMuted),
          ],
        ),
      ),
    );
  }
}
