import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/pages/dashboard_page.dart';
import 'package:tbc_screening_app/presentation/pages/education_page.dart';
import 'package:tbc_screening_app/presentation/pages/screening_form_page.dart';
import 'package:tbc_screening_app/presentation/pages/settings_page.dart'; // Add this import

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    // Replace these with your actual pages
    const DashboardPage(),
    const ScreeningFormPage(),
    const EducationPage(), // Assuming you have an EducationPage
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('TBC Screening App'),
      // ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: GNav(
        gap: 8,
        selectedIndex: _selectedIndex,
        onTabChange: (index) {
          if (index == 0) {
            context.read<DashboardCubit>().initData();
          }
          setState(() {
            _selectedIndex = index;
          });
        },
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        tabs: const [
          GButton(
            icon: Icons.dashboard,
            text: 'Dashboard',
          ),
          GButton(
            icon: Icons.assignment,
            text: 'Screening',
          ),
          GButton(
            icon: Icons.menu_book,
            text: 'Education',
          ),
          GButton(
            icon: Icons.settings,
            text: 'Settings',
          ),
        ],
      ),
    );
  }
}
