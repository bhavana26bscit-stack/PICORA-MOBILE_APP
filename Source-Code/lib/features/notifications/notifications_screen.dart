import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/models/app_notification.dart';
import '../../state/picora_controller.dart';

enum _NtfFilter { all, unread, places, account }

/// Modern blue-and-white Notifications Center with category icon badges,
/// crisp unread dot indicators, filter pills, swipe-to-dismiss with Undo,
/// Mark all read, Clear all confirmation, and deep links to destinations.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  _NtfFilter _filter = _NtfFilter.all;

  List<AppNotification> _applyFilter(List<AppNotification> items) {
    return switch (_filter) {
      _NtfFilter.all => items,
      _NtfFilter.unread => items.where((n) => !n.isRead).toList(),
      _NtfFilter.places => items
          .where(
            (n) =>
                n.category == NotificationCategory.discovery ||
                n.category == NotificationCategory.saved ||
                n.category == NotificationCategory.map ||
                n.category == NotificationCategory.studio,
          )
          .toList(),
      _NtfFilter.account => items
          .where(
            (n) =>
                n.category == NotificationCategory.account ||
                n.category == NotificationCategory.system,
          )
          .toList(),
    };
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    PicoraController ctrl,
  ) async {
    final tr = context.tr;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.crimson.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.delete_sweep_rounded,
                color: AppColors.crimson,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(tr.clearNotificationsTitle)),
          ],
        ),
        content: Text(
          tr.clearNotificationsBody,
          style: Theme.of(ctx).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.crimson,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(tr.clearAll),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      ctrl.clearAllNotifications();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(tr.ntfClearedMsg)));
      }
    }
  }

  void _dismissWithUndo(
    BuildContext context,
    PicoraController ctrl,
    AppNotification item,
  ) {
    final tr = context.tr;
    final removed = ctrl.removeNotification(item.id);
    if (removed == null) return;
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(tr.ntfRemovedMsg),
          action: SnackBarAction(
            label: tr.undo,
            textColor: AppColors.royalBlueLight,
            onPressed: () => ctrl.restoreNotification(removed),
          ),
        ),
      );
  }

  void _openItem(
    BuildContext context,
    PicoraController ctrl,
    AppNotification item,
  ) {
    HapticFeedback.selectionClick();
    ctrl.markNotificationRead(item.id);
    final photoId = item.relatedPhotoId;
    if (photoId != null && ctrl.photoById(photoId) != null) {
      AppRouter.openPlaceDetail(context, photoId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final tr = context.tr;
    final all = ctrl.notifications;
    final unreadCount = ctrl.unreadNotificationCount;
    final filtered = _applyFilter(all);

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final todayItems = filtered
        .where((n) => !n.createdAt.isBefore(startOfToday))
        .toList();
    final earlierItems = filtered
        .where((n) => n.createdAt.isBefore(startOfToday))
        .toList();

    return Scaffold(
      backgroundColor: context.canvasColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Pinned Header
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.pageGutter,
                AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                border: Border(bottom: BorderSide(color: context.hairlineColor)),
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
                        tooltip:
                            MaterialLocalizations.of(context).backButtonTooltip,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: context.inkPrimary,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr.notificationsEyebrow,
                              style: AppTypography.eyebrow(context)
                                  .copyWith(fontSize: 9.5),
                            ),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    tr.notificationsTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: unreadCount > 0
                                        ? context.accentColor
                                        : context.surfaceMutedColor,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.pillRadius,
                                    ),
                                  ),
                                  child: Text(
                                    tr.unreadCountLabel(unreadCount),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: unreadCount > 0
                                          ? Colors.white
                                          : context.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (all.isNotEmpty)
                        PopupMenuButton<String>(
                          tooltip: 'Options',
                          icon: Icon(
                            Icons.more_vert_rounded,
                            color: context.inkPrimary,
                          ),
                          onSelected: (value) {
                            if (value == 'read_all') {
                              ctrl.markAllNotificationsRead();
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(content: Text(tr.ntfAllReadMsg)),
                                );
                            } else if (value == 'clear_all') {
                              _confirmClearAll(context, ctrl);
                            }
                          },
                          itemBuilder: (ctx) => [
                            PopupMenuItem(
                              value: 'read_all',
                              enabled: unreadCount > 0,
                              child: Row(
                                children: [
                                  const Icon(Icons.done_all_rounded, size: 18),
                                  const SizedBox(width: 10),
                                  Text(tr.markAllRead),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'clear_all',
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.delete_sweep_outlined,
                                    size: 18,
                                    color: AppColors.crimson,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    tr.clearAll,
                                    style: const TextStyle(
                                      color: AppColors.crimson,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  // Filter chips + Quick mark-all / clear bar
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(left: 8),
                      children: [
                        _FilterChip(
                          label: '${tr.ntfFilterAll} (${all.length})',
                          selected: _filter == _NtfFilter.all,
                          onTap: () => setState(() => _filter = _NtfFilter.all),
                        ),
                        const SizedBox(width: 6),
                        _FilterChip(
                          label: '${tr.ntfFilterUnread} ($unreadCount)',
                          selected: _filter == _NtfFilter.unread,
                          onTap: () =>
                              setState(() => _filter = _NtfFilter.unread),
                        ),
                        const SizedBox(width: 6),
                        _FilterChip(
                          label: tr.ntfFilterPlaces,
                          selected: _filter == _NtfFilter.places,
                          onTap: () =>
                              setState(() => _filter = _NtfFilter.places),
                        ),
                        const SizedBox(width: 6),
                        _FilterChip(
                          label: tr.ntfFilterAccount,
                          selected: _filter == _NtfFilter.account,
                          onTap: () =>
                              setState(() => _filter = _NtfFilter.account),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Body
            Expanded(
              child: filtered.isEmpty
                  ? _NotificationsEmptyState(
                      isUnreadTab:
                          _filter == _NtfFilter.unread && all.isNotEmpty,
                      onShowAll: _filter != _NtfFilter.all && all.isNotEmpty
                          ? () => setState(() => _filter = _NtfFilter.all)
                          : null,
                    )
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageGutter,
                        AppSpacing.md,
                        AppSpacing.pageGutter,
                        AppSpacing.xxl,
                      ),
                      children: [
                        // Quick action strip
                        if (unreadCount > 0 || all.isNotEmpty)
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: SizedBox(
                              width: double.infinity,
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (unreadCount > 0)
                                    TextButton.icon(
                                      onPressed: () {
                                        ctrl.markAllNotificationsRead();
                                        ScaffoldMessenger.of(context)
                                          ..hideCurrentSnackBar()
                                          ..showSnackBar(
                                            SnackBar(
                                              content: Text(tr.ntfAllReadMsg),
                                            ),
                                          );
                                      },
                                      icon: const Icon(
                                        Icons.done_all_rounded,
                                        size: 16,
                                      ),
                                      label: Text(tr.markAllRead),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _confirmClearAll(context, ctrl),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 16,
                                      color: AppColors.crimson,
                                    ),
                                    label: Text(
                                      tr.clearAll,
                                      style: const TextStyle(
                                        color: AppColors.crimson,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (todayItems.isNotEmpty) ...[
                          _GroupHeader(title: tr.ntfToday),
                          const SizedBox(height: AppSpacing.xs),
                          ...List.generate(todayItems.length, (i) {
                            final item = todayItems[i];
                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: FadeSlideIn(
                                delay: Duration(
                                  milliseconds: i.clamp(0, 4) * 35,
                                ),
                                offsetY: 10,
                                child: _NotificationCard(
                                  item: item,
                                  onTap: () => _openItem(context, ctrl, item),
                                  onDismiss: () =>
                                      _dismissWithUndo(context, ctrl, item),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        if (earlierItems.isNotEmpty) ...[
                          _GroupHeader(title: tr.ntfEarlier),
                          const SizedBox(height: AppSpacing.xs),
                          ...List.generate(earlierItems.length, (i) {
                            final item = earlierItems[i];
                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: _NotificationCard(
                                item: item,
                                onTap: () => _openItem(context, ctrl, item),
                                onDismiss: () =>
                                    _dismissWithUndo(context, ctrl, item),
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: context.inkMuted,
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.onTap,
    required this.onDismiss,
  });

  final AppNotification item;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  ({IconData icon, Color color}) _styleFor(NotificationCategory category) =>
      switch (category) {
        NotificationCategory.discovery => (
            icon: Icons.explore_rounded,
            color: AppColors.royalBlue,
          ),
        NotificationCategory.saved => (
            icon: Icons.bookmark_rounded,
            color: AppColors.skyAccent,
          ),
        NotificationCategory.map => (
            icon: Icons.location_on_rounded,
            color: AppColors.tealBadge,
          ),
        NotificationCategory.studio => (
            icon: Icons.auto_fix_high_rounded,
            color: const Color(0xFF4F46E5),
          ),
        NotificationCategory.account => (
            icon: Icons.verified_user_rounded,
            color: const Color(0xFF0E7490),
          ),
        NotificationCategory.system => (
            icon: Icons.notifications_active_rounded,
            color: AppColors.amber,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(item.category);
    final unread = !item.isRead;
    final cardBg = unread
        ? (context.isDark
            ? AppColors.blueSoftDark.withValues(alpha: 0.72)
            : const Color(0xFFF0F5FF))
        : context.surfaceColor;
    final borderColor = unread
        ? context.accentColor.withValues(alpha: 0.30)
        : context.hairlineColor;

    return Dismissible(
      key: ValueKey('ntf-dismiss-${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.crimson,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 22,
        ),
      ),
      child: PressableScale(
        scaleFactor: 0.985,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: borderColor),
            boxShadow: AppSpacing.cardShadow(context),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category icon badge with optional unread dot
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: style.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(style.icon, color: style.color, size: 21),
                  ),
                  if (unread)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: AppColors.royalBlue,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: cardBg,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: unread
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: context.inkPrimary,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.relativeTime(item.createdAt),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight:
                                unread ? FontWeight.w700 : FontWeight.w500,
                            color: unread
                                ? context.accentColor
                                : context.inkMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: unread
                                ? context.inkPrimary.withValues(alpha: 0.85)
                                : context.inkSecondary,
                            height: 1.4,
                          ),
                    ),
                    if (item.actionLabel != null || unread) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (item.actionLabel != null)
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: context.surfaceColor,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.pillRadius,
                                  ),
                                  border: Border.all(
                                    color: context.accentColor
                                        .withValues(alpha: 0.30),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        item.actionLabel!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: context.accentColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 12,
                                      color: context.accentColor,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            const SizedBox.shrink(),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: context.tr.ntfRemovedMsg,
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            icon: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: context.inkMuted,
                            ),
                            onPressed: onDismiss,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationsEmptyState extends StatelessWidget {
  const _NotificationsEmptyState({
    required this.isUnreadTab,
    this.onShowAll,
  });

  final bool isUnreadTab;
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xxl,
          ),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
            border: Border.all(color: context.hairlineColor),
            boxShadow: AppSpacing.cardShadow(context),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 88,
                height: 88,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.accentSoftColor.withValues(alpha: 0.65),
                      ),
                    ),
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.brandGradient,
                        boxShadow: AppSpacing.accentGlow(alpha: 0.28),
                      ),
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                isUnreadTab ? tr.ntfNoUnreadTitle : tr.ntfEmptyTitle,
                textAlign: TextAlign.center,
                style: AppTypography.editorialHeadline(context.inkPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                isUnreadTab ? tr.ntfNoUnreadMsg : tr.ntfEmptyMsg,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (onShowAll != null) ...[
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton(
                  onPressed: onShowAll,
                  child: Text(tr.ntfFilterAll),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
