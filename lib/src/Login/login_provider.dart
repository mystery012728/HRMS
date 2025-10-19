import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hrms/core/routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginProvider extends ChangeNotifier {
  final TextEditingController identifierController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  bool _showPassword = false;
  String? _error;
  Map<String, dynamic>? _currentUser;

  bool get isLoading => _isLoading;
  bool get showPassword => _showPassword;
  String? get error => _error;
  Map<String, dynamic>? get currentUser => _currentUser;

  void togglePasswordVisibility() {
    _showPassword = !_showPassword;
    notifyListeners();
  }

  Future<void> login(BuildContext context) async {
    final id = identifierController.text.trim();
    final pass = passwordController.text.trim();

    if (id.isEmpty || pass.isEmpty) {
      _error = 'Please enter username/email and password';
      notifyListeners();
      _showSnack(context, _error!, Colors.red);
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Try by username first
      QuerySnapshot<Map<String, dynamic>> q = await _firestore
          .collection('staff')
          .where('username', isEqualTo: id)
          .limit(1)
          .get();

      if (q.docs.isEmpty) {
        // Try by email
        q = await _firestore
            .collection('staff')
            .where('email', isEqualTo: id)
            .limit(1)
            .get();
      }

      if (q.docs.isEmpty) {
        _setError('No account found for the provided identifier.');
        _showSnack(context, _error!, Colors.red);
        return;
      }

      final doc = q.docs.first;
      final data = doc.data();

      final savedPass = (data['password'] ?? '').toString();
      final isActive = (data['isActive'] ?? false) == true;

      if (!isActive) {
        _setError('Account is inactive. Contact admin.');
        _showSnack(context, _error!, Colors.red);
        return;
      }

      if (savedPass != pass) {
        _setError('Invalid credentials.');
        _showSnack(context, _error!, Colors.red);
        return;
      }

      _currentUser = {
        'id': doc.id,
        ...data,
      };

      // Persist session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('loggedInStaffId', doc.id);

      _isLoading = false;
      notifyListeners();

      // Navigate to app main area
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, Routes.bottomNavBar);
      }
    } catch (e) {
      _setError('Login failed: ${e.toString()}');
      _showSnack(context, _error!, Colors.red);
    }
  }

  void _setError(String message) {
    _isLoading = false;
    _error = message;
    notifyListeners();
  }

  void _showSnack(BuildContext context, String message, Color color) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color, duration: const Duration(seconds: 2)),
    );
  }

  @override
  void dispose() {
    identifierController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
