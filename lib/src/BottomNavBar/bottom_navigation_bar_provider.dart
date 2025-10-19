import 'package:flutter/material.dart';
import 'package:hrms/src/Home/home_screen.dart';
import 'package:hrms/src/Profile/profile_card_screen.dart';
import 'package:hrms/src/Staff/manage_staff_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BottomNavProvider extends ChangeNotifier {
  // Current selected index
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  // User role
  String _userRole = '';
  String get userRole => _userRole;

  // Loading state
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  // Initialize pages and nav items based on role
  List<Widget> _pages = [];
  List<NavItem> _navItems = [];

  List<Widget> get pages => _pages;
  List<NavItem> get navItems => _navItems;

  BottomNavProvider() {
    _initializeNavigation();
  }

  // Initialize navigation based on user role
  Future<void> _initializeNavigation() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Get logged-in user ID from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('loggedInStaffId');

      if (userId != null && userId.isNotEmpty) {
        // Fetch user data from Firestore staff collection
        final docSnapshot = await FirebaseFirestore.instance
            .collection('staff')
            .doc(userId)
            .get();

        if (docSnapshot.exists) {
          final data = docSnapshot.data();
          _userRole = data?['role']?.toString().toLowerCase().trim() ?? '';

          // Build navigation based on role
          _buildNavigationForRole();
        } else {
          // Default navigation if no user found
          _buildDefaultNavigation();
        }
      } else {
        // Default navigation if no logged-in user
        _buildDefaultNavigation();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error initializing navigation: $e');
      _buildDefaultNavigation();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Build navigation items based on user role
  void _buildNavigationForRole() {
    if (_userRole == 'staff') {
      // Staff users only see Home and Profile
      _pages = [
        const HomeScreenCompact(),
        const ProfileScreen(),
      ];

      _navItems = [
        NavItem(icon: Icons.house, label: 'Home'),
        NavItem(icon: Icons.person_outline, label: 'Profile'),
      ];
    } else {
      // Admin/Manager users see all options (Home, Staff, Profile)
      _pages = [
        const HomeScreenCompact(),
        const ManageStaffScreen(),
        const ProfileScreen(),
      ];

      _navItems = [
        NavItem(icon: Icons.house, label: 'Home'),
        NavItem(icon: Icons.groups, label: 'Staff'),
        NavItem(icon: Icons.person_outline, label: 'Profile'),
      ];
    }
  }

  // Default navigation (fallback)
  void _buildDefaultNavigation() {
    _pages = [
      const HomeScreenCompact(),
      const ProfileScreen(),
    ];

    _navItems = [
      NavItem(icon: Icons.house, label: 'Home'),
      NavItem(icon: Icons.person_outline, label: 'Profile'),
    ];
  }

  // Refresh navigation (call this after login or role change)
  Future<void> refreshNavigation() async {
    await _initializeNavigation();
  }

  // Update current index with validation
  void updateIndex(int index) {
    if (index >= 0 && index < _pages.length && _currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  // Navigate to specific page by name
  void navigateToHome() {
    updateIndex(0);
  }

  void navigateToProfile() {
    // Profile is always last in both configurations
    updateIndex(_pages.length - 1);
  }

  // Get current page widget
  Widget get currentPage => _pages.isNotEmpty ? _pages[_currentIndex] : const SizedBox();

  // Get current nav item
  NavItem? get currentNavItem => _navItems.isNotEmpty ? _navItems[_currentIndex] : null;

  // Check if on specific page
  bool get isOnHomePage => _currentIndex == 0;
  bool get isOnProfilePage => _currentIndex == _pages.length - 1;

  // Reset to home page
  void resetToHome() {
    _currentIndex = 0;
    notifyListeners();
  }

  // Get total number of pages
  int get pageCount => _pages.length;

  // Check if can go back
  bool get canGoBack => _currentIndex > 0;

  // Check if can go forward
  bool get canGoForward => _currentIndex < _pages.length - 1;

  // Navigate to previous page
  void goToPreviousPage() {
    if (canGoBack) {
      updateIndex(_currentIndex - 1);
    }
  }

  // Navigate to next page
  void goToNextPage() {
    if (canGoForward) {
      updateIndex(_currentIndex + 1);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}

// Model class for navigation items
class NavItem {
  final IconData icon;
  final String label;
  final Color? activeColor;
  final Color? inactiveColor;
  final IconData? selectedIcon;

  NavItem({
    required this.icon,
    required this.label,
    this.activeColor,
    this.inactiveColor,
    this.selectedIcon,
  });

  // Create a copy with updated values
  NavItem copyWith({
    IconData? icon,
    String? label,
    Color? activeColor,
    Color? inactiveColor,
    IconData? selectedIcon,
  }) {
    return NavItem(
      icon: icon ?? this.icon,
      label: label ?? this.label,
      activeColor: activeColor ?? this.activeColor,
      inactiveColor: inactiveColor ?? this.inactiveColor,
      selectedIcon: selectedIcon ?? this.selectedIcon,
    );
  }

  // Get the appropriate icon based on selection state
  IconData getIcon(bool isSelected) {
    return isSelected && selectedIcon != null ? selectedIcon! : icon;
  }
}
