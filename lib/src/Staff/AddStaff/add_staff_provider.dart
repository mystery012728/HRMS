import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class AddStaffProvider extends ChangeNotifier {
  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController employeeIdController = TextEditingController();
  final TextEditingController designationController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController organizationNameController = TextEditingController();
  final TextEditingController organizationTypeController = TextEditingController();
  final TextEditingController organizationInitialController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // State
  bool _isLoading = false;
  bool _showPassword = false;
  String? _selectedRole;

  bool get isLoading => _isLoading;
  bool get showPassword => _showPassword;
  String? get selectedRole => _selectedRole;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // SMTP Configuration - Replace with your actual credentials
  static const String smtpUsername = 'rajghag12728@gmail.com'; // Your Gmail
  static const String smtpPassword = '1123456789@Abc'; // Gmail App Password
  static const String senderName = 'HRMS System'; // Your organization name

  void togglePasswordVisibility() {
    _showPassword = !_showPassword;
    notifyListeners();
  }

  void setRole(String? role) {
    _selectedRole = role;
    notifyListeners();
  }

  Future<void> submitForm(
      BuildContext context, GlobalKey<FormState> formKey) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (_selectedRole == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a role'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      // Check if username already exists
      final usernameQuery = await _firestore
          .collection('staff')
          .where('username', isEqualTo: usernameController.text.trim())
          .get();

      if (usernameQuery.docs.isNotEmpty) {
        _isLoading = false;
        notifyListeners();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Username already exists!'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      // Check if employee ID already exists
      final employeeIdQuery = await _firestore
          .collection('staff')
          .where('employeeId', isEqualTo: employeeIdController.text.trim())
          .get();

      if (employeeIdQuery.docs.isNotEmpty) {
        _isLoading = false;
        notifyListeners();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Employee ID already exists!'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      final staffData = {
        'staffName': nameController.text.trim(),
        'employeeId': employeeIdController.text.trim(),
        'designation': designationController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'department': departmentController.text.trim(),
        'location': locationController.text.trim(),
        'organizationName': organizationNameController.text.trim(),
        'organizationType': organizationTypeController.text.trim(),
        'organizationInitial': organizationInitialController.text.trim(),
        'username': usernameController.text.trim(),
        'password': passwordController.text.trim(),
        'role': _selectedRole,
        'profileImageUrl': null,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('staff').add(staffData);

      // Send email with credentials
      await _sendCredentialsEmail(
        recipientEmail: emailController.text.trim(),
        staffName: nameController.text.trim(),
        username: usernameController.text.trim(),
        password: passwordController.text.trim(),
        role: _selectedRole!,
        organization: organizationNameController.text.trim(),
      );

      _isLoading = false;
      notifyListeners();

      // Clear all fields after successful submission
      clearAllFields();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Staff added successfully! Email sent with credentials.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _sendCredentialsEmail({
    required String recipientEmail,
    required String staffName,
    required String username,
    required String password,
    required String role,
    required String organization,
  }) async {
    try {
      // Configure Gmail SMTP server
      final smtpServer = gmail(smtpUsername, smtpPassword);

      // Create email message
      final message = Message()
        ..from = Address(smtpUsername, senderName)
        ..recipients.add(recipientEmail)
        ..subject = 'Welcome to $organization - Your Account Credentials'
        ..html = '''
          <!DOCTYPE html>
          <html>
          <head>
            <style>
              body {
                font-family: Arial, sans-serif;
                line-height: 1.6;
                color: #333;
              }
              .container {
                max-width: 600px;
                margin: 0 auto;
                padding: 20px;
                background-color: #f4f4f4;
              }
              .header {
                background-color: #4CAF50;
                color: white;
                padding: 20px;
                text-align: center;
                border-radius: 5px 5px 0 0;
              }
              .content {
                background-color: white;
                padding: 30px;
                border-radius: 0 0 5px 5px;
              }
              .credentials {
                background-color: #f9f9f9;
                padding: 15px;
                border-left: 4px solid #4CAF50;
                margin: 20px 0;
              }
              .credentials strong {
                color: #4CAF50;
              }
              .footer {
                text-align: center;
                margin-top: 20px;
                font-size: 12px;
                color: #777;
              }
              .button {
                display: inline-block;
                padding: 12px 30px;
                background-color: #4CAF50;
                color: white;
                text-decoration: none;
                border-radius: 5px;
                margin: 20px 0;
              }
            </style>
          </head>
          <body>
            <div class="container">
              <div class="header">
                <h1>Welcome to $organization</h1>
              </div>
              <div class="content">
                <h2>Hello $staffName,</h2>
                <p>Your staff account has been successfully created in our HRMS system. Below are your login credentials:</p>
                
                <div class="credentials">
                  <p><strong>Username:</strong> $username</p>
                  <p><strong>Password:</strong> $password</p>
                  <p><strong>Role:</strong> $role</p>
                </div>
                
                <p><strong>Important Security Information:</strong></p>
                <ul>
                  <li>Please change your password after your first login</li>
                  <li>Do not share your credentials with anyone</li>
                  <li>Keep this email secure for your reference</li>
                </ul>
                
                <p>If you have any questions or need assistance, please contact your administrator.</p>
                
                <div class="footer">
                  <p>This is an automated email. Please do not reply to this message.</p>
                  <p>&copy; ${DateTime.now().year} $organization. All rights reserved.</p>
                </div>
              </div>
            </div>
          </body>
          </html>
        ''';

      // Send email
      final sendReport = await send(message, smtpServer);
      print('Email sent successfully: ${sendReport.toString()}');
    } catch (e) {
      print('Error sending email: $e');
      // Don't throw exception, just log the error
      // The staff is already created in Firestore
    }
  }

  void clearAllFields() {
    nameController.clear();
    employeeIdController.clear();
    designationController.clear();
    emailController.clear();
    phoneController.clear();
    departmentController.clear();
    locationController.clear();
    organizationNameController.clear();
    organizationTypeController.clear();
    organizationInitialController.clear();
    usernameController.clear();
    passwordController.clear();
    _selectedRole = null;
    _showPassword = false;
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    employeeIdController.dispose();
    designationController.dispose();
    emailController.dispose();
    phoneController.dispose();
    departmentController.dispose();
    locationController.dispose();
    organizationNameController.dispose();
    organizationTypeController.dispose();
    organizationInitialController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
