import 'package:flutter/material.dart';
import 'package:hrms/constant/app_colors.dart';
import 'package:hrms/src/Home/home_screen.dart';
import 'package:hrms/src/Profile/profile_screen.dart';
import 'package:provider/provider.dart';
import 'bottom_navigation_bar_provider.dart';

class BottomNavScreen extends StatelessWidget {
  const BottomNavScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BottomNavProvider()
        ..setPages([
          const HomeScreenCompact(),
          const ProfileScreen(),
        ]),
      child: const BottomNavScreenContent(),
    );
  }
}

class BottomNavScreenContent extends StatelessWidget {
  const BottomNavScreenContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BottomNavProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Main content
          IndexedStack(
            index: provider.currentIndex,
            children: provider.pages,
          ),

          // Floating bottom navigation bar
          Positioned(
            left: 50,
            right: 50,
            bottom: 40,
            child: _FloatingBottomNavBar(provider: provider),
          ),
        ],
      ),
    );
  }
}

class _FloatingBottomNavBar extends StatelessWidget {
  final BottomNavProvider provider;

  const _FloatingBottomNavBar({
    Key? key,
    required this.provider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(
          provider.navItems.length,
              (index) => _buildNavItem(
            context: context,
            navItem: provider.navItems[index],
            index: index,
            provider: provider,
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required NavItem navItem,
    required int index,
    required BottomNavProvider provider,
  }) {
    final isSelected = provider.currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => provider.updateIndex(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF9FE870) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  navItem.icon,
                  color: isSelected ? Colors.black : Colors.grey,
                  size: 24,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    navItem.label,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
