import 'package:flutter/material.dart';

class BottomNavProvider extends ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void updateIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  // Navigation pages list management
  List<Widget> _pages = [];

  List<Widget> get pages => _pages;

  void setPages(List<Widget> pages) {
    _pages = pages;
  }

  // Navigation items data
  final List<NavItem> _navItems = [
    NavItem(icon: Icons.grid_view, label: 'Home'),
    NavItem(icon: Icons.person_outline, label: 'Profile'),
  ];

  List<NavItem> get navItems => _navItems;

  // Add new navigation item
  void addNavItem(NavItem item) {
    _navItems.add(item);
    notifyListeners();
  }

  // Remove navigation item
  void removeNavItem(int index) {
    if (index >= 0 && index < _navItems.length) {
      _navItems.removeAt(index);
      if (_currentIndex >= _navItems.length) {
        _currentIndex = _navItems.length - 1;
      }
      notifyListeners();
    }
  }
}

// Model class for navigation items
class NavItem {
  final IconData icon;
  final String label;

  NavItem({
    required this.icon,
    required this.label,
  });
}
