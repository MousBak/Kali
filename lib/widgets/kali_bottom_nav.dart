import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Or use standard icons if SVGs not ready
import 'package:kali_app/l10n/app_localizations.dart';

class KaliBottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const KaliBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: l10n.navHome,
                isActive: selectedIndex == 0,
                onTap: () => onItemTapped(0),
                activeColor: colors.primary,
              ),
              _NavItem(
                icon: Icons.edit_calendar_rounded,
                label: l10n.navLog,
                isActive: selectedIndex == 1,
                onTap: () => onItemTapped(1),
                activeColor: colors.primary,
              ),
              _NavItem(
                icon: Icons.fitness_center_rounded,
                label: l10n.navCoach,
                isActive: selectedIndex == 2,
                onTap: () => onItemTapped(2),
                activeColor: colors.primary,
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: l10n.navProfile,
                isActive: selectedIndex == 3,
                onTap: () => onItemTapped(3),
                activeColor: colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Color activeColor;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? activeColor : Theme.of(context).unselectedWidgetColor;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
