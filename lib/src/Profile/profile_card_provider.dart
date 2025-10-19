import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileCardProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Organization Details
  String organizationName = '';
  String organizationType = '';
  String organizationInitial = '';

  // Staff Details
  String staffName = '';
  String employeeId = '';
  String designation = '';
  String email = '';
  String phone = '';
  String department = '';
  String location = '';
  String? profileImageUrl;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Fetch staff data by employee ID or username
  Future<void> fetchStaffData(String identifier, {bool byEmployeeId = true}) async {
    _isLoading = true;
    notifyListeners();

    try {
      QuerySnapshot querySnapshot;

      if (byEmployeeId) {
        querySnapshot = await _firestore
            .collection('staff')
            .where('employeeId', isEqualTo: identifier)
            .limit(1)
            .get();
      } else {
        querySnapshot = await _firestore
            .collection('staff')
            .where('username', isEqualTo: identifier)
            .limit(1)
            .get();
      }

      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data() as Map<String, dynamic>;

        // Update staff details
        staffName = data['staffName'] ?? '';
        employeeId = data['employeeId'] ?? '';
        designation = data['designation'] ?? '';
        email = data['email'] ?? '';
        phone = data['phone'] ?? '';
        department = data['department'] ?? '';
        location = data['location'] ?? '';
        profileImageUrl = data['profileImageUrl'];

        // Update organization details
        organizationName = data['organizationName'] ?? '';
        organizationType = data['organizationType'] ?? '';
        organizationInitial = data['organizationInitial'] ?? '';
      }
    } catch (e) {
      debugPrint('Error fetching staff data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Stream staff data for real-time updates
  Stream<DocumentSnapshot> streamStaffData(String documentId) {
    return _firestore.collection('staff').doc(documentId).snapshots();
  }

  // Update profile from document snapshot (with notification)
  void updateFromSnapshot(DocumentSnapshot snapshot) {
    if (snapshot.exists) {
      final data = snapshot.data() as Map<String, dynamic>;

      staffName = data['staffName'] ?? '';
      employeeId = data['employeeId'] ?? '';
      designation = data['designation'] ?? '';
      email = data['email'] ?? '';
      phone = data['phone'] ?? '';
      department = data['department'] ?? '';
      location = data['location'] ?? '';
      profileImageUrl = data['profileImageUrl'];
      organizationName = data['organizationName'] ?? '';
      organizationType = data['organizationType'] ?? '';
      organizationInitial = data['organizationInitial'] ?? '';

      notifyListeners();
    }
  }

  // Update profile from document snapshot WITHOUT notifying listeners
  // This prevents rebuild loops when used with StreamBuilder + Consumer
  void updateFromSnapshotSilent(DocumentSnapshot snapshot) {
    if (snapshot.exists) {
      final data = snapshot.data() as Map<String, dynamic>;

      final newStaffName = data['staffName'] ?? '';
      final newEmployeeId = data['employeeId'] ?? '';
      final newDesignation = data['designation'] ?? '';
      final newEmail = data['email'] ?? '';
      final newPhone = data['phone'] ?? '';
      final newDepartment = data['department'] ?? '';
      final newLocation = data['location'] ?? '';
      final newProfileImageUrl = data['profileImageUrl'];
      final newOrganizationName = data['organizationName'] ?? '';
      final newOrganizationType = data['organizationType'] ?? '';
      final newOrganizationInitial = data['organizationInitial'] ?? '';

      // Only update and notify if data actually changed
      bool hasChanged =
          staffName != newStaffName ||
              employeeId != newEmployeeId ||
              designation != newDesignation ||
              email != newEmail ||
              phone != newPhone ||
              department != newDepartment ||
              location != newLocation ||
              profileImageUrl != newProfileImageUrl ||
              organizationName != newOrganizationName ||
              organizationType != newOrganizationType ||
              organizationInitial != newOrganizationInitial;

      if (hasChanged) {
        staffName = newStaffName;
        employeeId = newEmployeeId;
        designation = newDesignation;
        email = newEmail;
        phone = newPhone;
        department = newDepartment;
        location = newLocation;
        profileImageUrl = newProfileImageUrl;
        organizationName = newOrganizationName;
        organizationType = newOrganizationType;
        organizationInitial = newOrganizationInitial;

        notifyListeners();
      }
    }
  }

  // Update profile data
  void updateProfile({
    String? name,
    String? id,
    String? role,
    String? emailAddress,
    String? phoneNumber,
    String? dept,
    String? officeLocation,
    String? imageUrl,
  }) {
    if (name != null) staffName = name;
    if (id != null) employeeId = id;
    if (role != null) designation = role;
    if (emailAddress != null) email = emailAddress;
    if (phoneNumber != null) phone = phoneNumber;
    if (dept != null) department = dept;
    if (officeLocation != null) location = officeLocation;
    if (imageUrl != null) profileImageUrl = imageUrl;
    notifyListeners();
  }

  // Update organization details
  void updateOrganization({
    String? name,
    String? type,
    String? initial,
  }) {
    if (name != null) organizationName = name;
    if (type != null) organizationType = type;
    if (initial != null) organizationInitial = initial;
    notifyListeners();
  }

  // Share profile functionality
  Future<void> shareProfile(BuildContext context) async {
    try {
      await Share.share(
        'Employee Profile\n\n'
            'Name: $staffName\n'
            'Employee ID: $employeeId\n'
            'Designation: $designation\n'
            'Email: $email\n'
            'Phone: $phone\n'
            'Department: $department\n'
            'Location: $location\n'
            'Organization: $organizationName',
        subject: 'Digital ID - $organizationName',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}