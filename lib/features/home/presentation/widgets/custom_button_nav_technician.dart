/*import 'package:flutter/material.dart';

class CustomBottomNavBarTechnician extends StatefulWidget {
  const CustomBottomNavBarTechnician({super.key});

  @override
  State<CustomBottomNavBarTechnician> createState() =>
      _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBarTechnician> {
  int selectedIndex = 0;

  final List<NavBarItem> items = [
    NavBarItem(icon: Icons.dashboard_outlined, label: 'Dashboard'),
    NavBarItem(icon: Icons.mark_email_unread_outlined, label: 'Requests'),
    NavBarItem(icon: Icons.work_history_outlined, label: 'Jobs'),
    NavBarItem(icon: Icons.badge_outlined, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xffF8F9FD),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (index) {
            final isSelected = selectedIndex == index;
            final color = isSelected
                ? const Color(0xff1554B8)
                : const Color(0xff41444B);

            return Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(items[index].icon, color: color, size: 24),
                    const SizedBox(height: 5),
                    Text(
                      items[index].label,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class NavBarItem {
  final IconData icon;
  final String label;

  NavBarItem({required this.icon, required this.label});
}
*/

import 'package:final_depi/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Technician bottom navigation bar.
/// It holds no state: the parent (TechnicianShell) owns [currentIndex]
/// and reacts to [onTap] by switching the visible tab.
class DashboardBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const DashboardBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<IconData> icons = [
    Icons.grid_view_outlined,
    Icons.mark_email_unread_outlined,
    Icons.work_outline,
    Icons.badge_outlined,
  ];

  static const List<String> labels = ['Dashboard', 'Requests', 'Jobs', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorsApp.whiteColor,
        boxShadow: [
          BoxShadow(
            color: ColorsApp.greyColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 65,
          child: Row(
            children: List.generate(icons.length, (i) {
              final isSelected = currentIndex == i;
              final color =
                  isSelected ? ColorsApp.primaryColor : ColorsApp.greyColor;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icons[i], size: 23, color: color),
                      const SizedBox(height: 4),
                      Text(
                        labels[i],
                        style: TextStyle(
                          fontSize: 11,
                          color: color,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
