import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

class MyStaffProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<DocumentSnapshot> _allStaff = [];
  List<DocumentSnapshot> _filteredStaff = [];
  bool _isLoading = true;
  String _error = '';
  String _searchQuery = '';
  String _filterRole = 'All';

  StreamSubscription<QuerySnapshot>? _staffSubscription;

  // Getters
  List<DocumentSnapshot> get filteredStaff => _filteredStaff;
  bool get isLoading => _isLoading;
  String get error => _error;
  String get searchQuery => _searchQuery;
  String get filterRole => _filterRole;

  int get totalStaff => _allStaff.length;
  int get activeStaff => _allStaff.where((doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return data?['isActive'] == true;
  }).length;

  int get adminCount => _allStaff.where((doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return data?['role'] == 'Admin';
  }).length;

  int get staffCount => _allStaff.where((doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return data?['role'] == 'Staff';
  }).length;

  // Initialize and listen to Firestore
  void initializeStaffListener() {
    _isLoading = true;
    _error = '';
    notifyListeners();

    _staffSubscription?.cancel();
    _staffSubscription = _firestore
        .collection('staff')
        .snapshots()
        .listen(
          (snapshot) {
        _allStaff = snapshot.docs;
        _applyFilters();
        _isLoading = false;
        _error = '';
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // Search functionality
  void updateSearchQuery(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
    notifyListeners();
  }

  // Filter by role
  void updateRoleFilter(String role) {
    _filterRole = role;
    _applyFilters();
    notifyListeners();
  }

  // Apply search and filter logic
  void _applyFilters() {
    _filteredStaff = List.from(_allStaff);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      _filteredStaff = _filteredStaff.where((doc) {
        final data = doc.data() as Map<String, dynamic>?;
        if (data == null) return false;

        final name = (data['staffName'] ?? '').toString().toLowerCase();
        final employeeId = (data['employeeId'] ?? '').toString().toLowerCase();
        final email = (data['email'] ?? '').toString().toLowerCase();

        return name.contains(_searchQuery) ||
            employeeId.contains(_searchQuery) ||
            email.contains(_searchQuery);
      }).toList();
    }

    // Apply role filter
    if (_filterRole != 'All') {
      _filteredStaff = _filteredStaff.where((doc) {
        final data = doc.data() as Map<String, dynamic>?;
        return data?['role'] == _filterRole;
      }).toList();
    }
  }

  // Toggle staff active status
  Future<void> toggleStaffStatus(String docId, bool currentStatus) async {
    try {
      await _firestore.collection('staff').doc(docId).update({
        'isActive': !currentStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Delete staff
  Future<void> deleteStaff(String docId) async {
    try {
      await _firestore.collection('staff').doc(docId).delete();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Refresh data
  void refresh() {
    _isLoading = true;
    _error = '';
    notifyListeners();
    // The listener will automatically update when data changes
    // We can also manually trigger a fetch if needed
    initializeStaffListener();
  }

  // Clear filters
  void clearFilters() {
    _searchQuery = '';
    _filterRole = 'All';
    _applyFilters();
    notifyListeners();
  }

  @override
  void dispose() {
    _staffSubscription?.cancel();
    super.dispose();
  }
}