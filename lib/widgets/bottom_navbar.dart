import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppTheme.white,
        border: Border(top: BorderSide(color: AppTheme.line)),
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: NavigationBar(
            height: 72,
            elevation: 0,
            backgroundColor: Colors.transparent,
            selectedIndex: currentIndex,
            onDestinationSelected: onTap,
            indicatorColor: AppTheme.aqua,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, color: AppTheme.primary),
                selectedIcon: Icon(Icons.home_rounded, color: AppTheme.primary),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined, color: AppTheme.primary),
                selectedIcon: Icon(Icons.calendar_month, color: AppTheme.primary),
                label: 'Kegiatan',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
