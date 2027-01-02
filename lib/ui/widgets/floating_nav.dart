import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Presentation data only: destinations and permissions stay with each shell.
class FloatingNavItem {
  const FloatingNavItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Crisp flat hairline bottom navigation bar from Pair B · Sunlit Modern.
/// Bright surface with 1px top divider, vivid emerald/cobalt active icon.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    this.underlined = false,
  });

  final List<FloatingNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool underlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(child: _item(items[index], index)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(FloatingNavItem item, int index) {
    final selected = index == selectedIndex;
    final activeIconColor = underlined
        ? AppColors.primary
        : AppColors.brandGreen;
    final labelColor = selected
        ? (underlined ? AppColors.primary : AppColors.textPrimary)
        : AppColors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        key: ValueKey('floating-nav-${item.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => onTap(index),
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? item.activeIcon : item.icon,
                  size: 22,
                  color: selected ? activeIconColor : AppColors.textSecondary,
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 10.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
