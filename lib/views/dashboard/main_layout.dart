import 'package:flutter/material.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:food_hygiene_app/views/archived/archive_screen.dart';
import 'package:food_hygiene_app/views/dashboard/dashboard_screen.dart';
import 'package:food_hygiene_app/views/profile/profile_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  bool _enableControls = false;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // If user is NOT on Dashboard, go back to Dashboard instead of exiting
        if (_selectedIndex != 0) {
          setState(() {
            _selectedIndex = 0;
          });
          return false; // Prevent exiting the app
        }
        return true; // Allow default back behavior if already on Dashboard
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: _selectedIndex == 0
            ? AppBar(
              automaticallyImplyLeading: false,
                centerTitle: true,
                title: const Text(
                  "Food Hygiene Manager",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                backgroundColor: AppColors.primaryBlue,
                elevation: 0,
                actions: [
                  IconButton(
                    icon: Icon(
                      _enableControls ? Icons.lock_open : Icons.lock_outline,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        _enableControls = !_enableControls;
                      });
                    },
                  ),
                ],
              )
            : null,
        body: _selectedIndex == 0
            ? DashboardContent(enableControls: _enableControls)
            : _selectedIndex == 1
                ? const ArchiveScreen()
                : const ProfileScreen(),
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primaryBlue,
          unselectedItemColor: Colors.grey[600],
          selectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          elevation: 10,
          items: [
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.dashboard, 0),
              label: "Dashboard",
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.archive, 1),
              label: "Archives",
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.person, 2),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, int index) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: _selectedIndex == index
            ? AppColors.primaryBlue.withOpacity(0.2)
            : Colors.transparent,
      ),
      child: Icon(icon, size: 24),
    );
  }
}
