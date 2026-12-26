import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'picora_nav_icons.dart';

/// Modern floating 5-tab bottom navigation bar featuring custom geometric
/// duotone vector icons, crisp labels, pill highlights, and smooth transitions.
class PicoraBottomNav extends StatelessWidget {
  const PicoraBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  static const List<_TabMeta> _tabs = [
    _TabMeta(label: 'Home', iconType: PicoraNavIconType.home),
    _TabMeta(label: 'Explore', iconType: PicoraNavIconType.explore),
    _TabMeta(label: 'Gallery', iconType: PicoraNavIconType.gallery),
    _TabMeta(label: 'Saved', iconType: PicoraNavIconType.saved),
    _TabMeta(label: 'Profile', iconType: PicoraNavIconType.profile),
  ];

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final labels = [
      tr.navHome,
      tr.navExplore,
      tr.navGallery,
      tr.navSaved,
      tr.navProfile,
    ];
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final horizontalPad = AppSpacing.isCompact(context) ? 10.0 : 16.0;
    final bg = context.isDark
        ? AppColors.darkSurface.withValues(alpha: 0.96)
        : AppColors.lightSurface.withValues(alpha: 0.98);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPad,
        0,
        horizontalPad,
        bottomPadding > 0 ? bottomPadding + 6 : AppSpacing.md,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            constraints: const BoxConstraints(minHeight: 74),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: context.hairlineColor, width: 1),
              boxShadow: AppSpacing.floatingShadow(context),
            ),
            child: Row(
              children: List.generate(_tabs.length, (index) {
                final tab = _tabs[index];
                return _NavItem(
                  iconType: tab.iconType,
                  label: labels[index],
                  selected: currentIndex == index,
                  onTap: () => onSelect(index),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabMeta {
  const _TabMeta({
    required this.label,
    required this.iconType,
  });

  final String label;
  final PicoraNavIconType iconType;
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.iconType,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final PicoraNavIconType iconType;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final activeColor = context.accentColor;
    final inactiveColor = context.inkMuted;
    final labelColor = widget.selected ? activeColor : inactiveColor;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.90 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.selected ? 14 : 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: widget.selected
                        ? context.accentSoftColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                  ),
                  child: PicoraNavIcon(
                    type: widget.iconType,
                    selected: widget.selected,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        widget.selected ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: widget.selected ? -0.1 : 0.0,
                    color: labelColor,
                  ),
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  width: widget.selected ? 4 : 0,
                  height: widget.selected ? 4 : 0,
                  decoration: BoxDecoration(
                    color: activeColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
