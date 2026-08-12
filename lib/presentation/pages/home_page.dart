import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/pages/dashboard_page.dart';
import 'package:tbc_screening_app/presentation/pages/education_page.dart';
import 'package:tbc_screening_app/presentation/pages/screening_form_page.dart';
import 'package:tbc_screening_app/presentation/pages/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Kept alive via IndexedStack so switching tabs doesn't rebuild each page
  // from scratch. This removes the jank/reload when returning to the dashboard.
  static const List<Widget> _pages = [
    DashboardPage(),
    ScreeningFormPage(),
    EducationPage(),
    SettingsPage(),
  ];

  void _onTabChange(int index) {
    if (index == _selectedIndex) return;
    if (index == 0) {
      context.read<DashboardCubit>().initData();
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: _ModernBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onTabChange,
        items: const [
          _NavItemData(
              icon: Icons.dashboard_outlined,
              activeIcon: Icons.dashboard_rounded,
              label: 'Beranda'),
          _NavItemData(
              icon: Icons.assignment_outlined,
              activeIcon: Icons.assignment_rounded,
              label: 'Skrining'),
          _NavItemData(
              icon: Icons.menu_book_outlined,
              activeIcon: Icons.menu_book_rounded,
              label: 'Edukasi'),
          _NavItemData(
              icon: Icons.settings_outlined,
              activeIcon: Icons.settings_rounded,
              label: 'Setelan'),
        ],
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class _ModernBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<_NavItemData> items;

  const _ModernBottomNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  static const Color _accent = Color(0xFF2F6BFF);
  static const Color _accent2 = Color(0xFF00C2CB);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 74,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: _accent.withOpacity(0.16),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(items.length, (index) {
            final bool selected = index == currentIndex;
            return Expanded(
              child: _NavButton(
                data: items[index],
                selected: selected,
                accent: _accent,
                accent2: _accent2,
                onTap: () => onTap(index),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final _NavItemData data;
  final bool selected;
  final Color accent;
  final Color accent2;
  final VoidCallback onTap;

  const _NavButton({
    required this.data,
    required this.selected,
    required this.accent,
    required this.accent2,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      splashColor: accent.withOpacity(0.08),
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            scale: selected ? 1.0 : 0.9,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: selected
                    ? LinearGradient(
                        colors: [accent, accent2],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: selected ? null : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: accent.withOpacity(0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                selected ? data.activeIcon : data.icon,
                color: selected ? Colors.white : Colors.blueGrey.shade300,
                size: 24,
              ),
            ),
          ),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 250),
            style: TextStyle(
              fontSize: selected ? 11.5 : 11,
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              color: selected ? accent : Colors.blueGrey.shade300,
            ),
            child: Text(data.label),
          ),
        ],
      ),
    );
  }
}
