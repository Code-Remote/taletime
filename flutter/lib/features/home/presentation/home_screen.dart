import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/presentation/theme/theme.dart';

/// Home screen - main container with bottom navigation
/// This screen acts as the shell for all main app sections (deals, search, saved, account)
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      backgroundColor: Colors.white,
      bottomNavigationBar: SafeArea(
        top: false,
        left: false,
        right: false,
        bottom: true,
        minimum: const EdgeInsets.only(bottom: 29),
        child: _buildBottomNavigationBar(context),
      ),
      body: Stack(
        children: [
          navigationShell,
          IgnorePointer(
            child: _buildBottomShadow(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    

    return Container(
      height: 64,
      alignment: Alignment.center,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 64,
            width: 320,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.appBarBackground,
              borderRadius: BorderRadius.circular(24),
            ),
            child: BottomNavigationBar(
              onTap: (index) => _onItemTapped(index),
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              landscapeLayout: BottomNavigationBarLandscapeLayout.spread,
              backgroundColor: Colors.transparent,
              selectedItemColor: AppColors.textWhite,
              unselectedItemColor: AppColors.textLight,
              selectedLabelStyle: const TextStyle(
                
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              currentIndex: navigationShell.currentIndex,
              enableFeedback: false,
              items: [
                _buildNavigationItem(
                  icon: Icons.home,
                  label: 'Deals',
                  isSelected: navigationShell.currentIndex == 0,
                ),
                _buildNavigationItem(
                  icon: Icons.search,
                  label: 'Search',
                  isSelected: navigationShell.currentIndex == 1,
                ),
                _buildNavigationItem(
                  icon: Icons.bookmark,
                  label: 'Saved',
                  isSelected: navigationShell.currentIndex == 2,
                ),
                _buildNavigationItem(
                  icon: Icons.settings,
                  label: 'Options',
                  isSelected: navigationShell.currentIndex == 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomShadow() {
    return Container(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 64,
        width: 320,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.backgroundDark.withOpacity(0.2),
              blurRadius: 40,
              offset: const Offset(0, -4),
            ),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavigationItem({
    required IconData icon,
    required String label,
    required bool isSelected,
  }) {
    return BottomNavigationBarItem(
      backgroundColor: Colors.transparent,
      icon: Icon(
        icon,
        size: 24,
        color: isSelected ? AppColors.textWhite : AppColors.textLight,
      ),
      label: label,
    );
  }

  void _onItemTapped(int index) {
    // Use goBranch to navigate to the selected branch
    // This maintains the navigation state for each branch
    navigationShell.goBranch(
      index,
      // A common pattern when switching branches is to use a IndexedStack.
      // This is the default behavior when using StatefulShellRoute.indexedStack
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
