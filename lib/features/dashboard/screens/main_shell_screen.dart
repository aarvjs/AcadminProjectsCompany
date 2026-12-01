import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../courses/screens/my_courses_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../rewards/screens/my_rewards_screen.dart';
import '../widgets/dashboard_drawer.dart';
import 'home_dashboard_screen.dart';

/// Main authenticated shell with persistent 4-tab bottom navigation bar
/// (`Home`, `Courses`, `Rewards`, `Profile`) matching the reference screens.
class MainShellScreen extends StatefulWidget {
  final int initialIndex;

  const MainShellScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeDashboardScreen(
        onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
        onSwitchTab: _selectTab,
      ),
      MyCoursesScreen(onBack: () => _selectTab(0)),
      MyRewardsScreen(onBack: () => _selectTab(0)),
      ProfileScreen(onBack: () => _selectTab(0)),
    ];

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: DashboardDrawer(onSelectTab: _selectTab),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _BottomNavItem(
                  label: 'Home',
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  selected: _currentIndex == 0,
                  useSolidPill: true,
                  onTap: () => _selectTab(0),
                ),
                _BottomNavItem(
                  label: 'Courses',
                  icon: Icons.school_outlined,
                  activeIcon: Icons.school_rounded,
                  selected: _currentIndex == 1,
                  onTap: () => _selectTab(1),
                ),
                _BottomNavItem(
                  label: 'Rewards',
                  icon: Icons.card_giftcard_outlined,
                  activeIcon: Icons.card_giftcard_rounded,
                  selected: _currentIndex == 2,
                  onTap: () => _selectTab(2),
                ),
                _BottomNavItem(
                  label: 'Profile',
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  selected: _currentIndex == 3,
                  onTap: () => _selectTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final bool useSolidPill;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    this.useSolidPill = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool solidActive = selected && useSolidPill;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: solidActive
              ? AppColors.primary
              : (selected ? AppColors.surfaceSoftBlue : Colors.transparent),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? activeIcon : icon,
              size: 24,
              color: solidActive
                  ? Colors.white
                  : (selected ? AppColors.primary : AppColors.textPrimary),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: solidActive
                    ? Colors.white
                    : (selected ? AppColors.primary : AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
