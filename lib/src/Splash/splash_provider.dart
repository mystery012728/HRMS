import 'package:flutter/material.dart';
  import 'dart:async';
  import 'package:shared_preferences/shared_preferences.dart';
  import 'package:hrms/core/routes.dart';

  class SplashProvider extends ChangeNotifier {
    bool _isInitialized = false;
    double _loadingProgress = 0.0;
    String _loadingMessage = 'Initializing...';
    bool _isLoggedIn = false;

    bool get isInitialized => _isInitialized;
    double get loadingProgress => _loadingProgress;
    String get loadingMessage => _loadingMessage;
    bool get isLoggedIn => _isLoggedIn;

  // Simulated initialization tasks
  Future<void> initializeApp(BuildContext context) async {
    try {
      // Step 1: Check authentication
      await _updateProgress(0.2, 'Checking authentication...');
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getString('loggedInStaffId');
      _isLoggedIn = id != null && id.isNotEmpty;
      await _checkAuthentication();

      // Step 2: Load app configuration
      await _updateProgress(0.4, 'Loading configuration...');
      await _loadConfiguration();

      // Step 3: Initialize database
      await _updateProgress(0.6, 'Setting up database...');
      await _initializeDatabase();

      // Step 4: Load user preferences
      await _updateProgress(0.8, 'Loading preferences...');
      await _loadUserPreferences();

      // Step 5: Final setup
      await _updateProgress(1.0, 'Almost ready...');
      await _finalSetup();

      _isInitialized = true;
      notifyListeners();

      // Navigate to appropriate screen
      await Future.delayed(const Duration(milliseconds: 500));
      _navigateToNextScreen(context);
    } catch (e) {
      _handleInitializationError(context, e);
    }
  }

  Future<void> _updateProgress(double progress, String message) async {
    _loadingProgress = progress;
    _loadingMessage = message;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 800));
  }

  Future<void> _checkAuthentication() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('loggedInStaffId');
    _isLoggedIn = id != null && id.isNotEmpty;
    await Future.delayed(const Duration(milliseconds: 200));
  }

  Future<void> _loadConfiguration() async {
    // TODO: Load app configuration from local storage or API
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _initializeDatabase() async {
    // TODO: Initialize local database (SQLite, Hive, etc.)
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _loadUserPreferences() async {
    // TODO: Load user preferences and settings
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _finalSetup() async {
    // TODO: Any final setup tasks
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _navigateToNextScreen(BuildContext context) {
    if (_isLoggedIn) {
      Navigator.of(context).pushReplacementNamed(Routes.bottomNavBar);
    } else {
      Navigator.of(context).pushReplacementNamed(Routes.login);
    }
  }

  void _handleInitializationError(BuildContext context, dynamic error) {
    _loadingMessage = 'Initialization failed';
    notifyListeners();

    // Show error dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Initialization Error'),
        content: Text('Failed to initialize app: ${error.toString()}'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              initializeApp(context);
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void reset() {
    _isInitialized = false;
    _loadingProgress = 0.0;
    _loadingMessage = 'Initializing...';
    notifyListeners();
  }
}
