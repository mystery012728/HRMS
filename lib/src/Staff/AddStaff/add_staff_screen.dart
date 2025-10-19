import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hrms/constant/app_colors.dart';
import 'add_staff_provider.dart';

class AddStaffScreen extends StatefulWidget {
  const AddStaffScreen({Key? key}) : super(key: key);

  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AddStaffProvider>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Add Staff'),
        backgroundColor: AppColor.primary,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Personal Information'),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.nameController,
                    label: 'Staff Name',
                    icon: Icons.person,
                    validator: (value) =>
                    value?.isEmpty ?? true ? 'Name is required' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.employeeIdController,
                    label: 'Employee ID',
                    icon: Icons.badge,
                    validator: (value) => value?.isEmpty ?? true
                        ? 'Employee ID is required'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.designationController,
                    label: 'Designation',
                    icon: Icons.work,
                    validator: (value) =>
                    value?.isEmpty ?? true ? 'Designation is required' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildRoleDropdown(provider),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Contact Details'),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.emailController,
                    label: 'Email',
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Email is required';
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                          .hasMatch(value!)) {
                        return 'Enter valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.phoneController,
                    label: 'Phone',
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                    validator: (value) =>
                    value?.isEmpty ?? true ? 'Phone is required' : null,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Organization Details'),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.departmentController,
                    label: 'Department',
                    icon: Icons.business,
                    validator: (value) =>
                    value?.isEmpty ?? true ? 'Department is required' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.locationController,
                    label: 'Location',
                    icon: Icons.location_on,
                    validator: (value) =>
                    value?.isEmpty ?? true ? 'Location is required' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.organizationNameController,
                    label: 'Organization Name',
                    icon: Icons.apartment,
                    validator: (value) => value?.isEmpty ?? true
                        ? 'Organization name is required'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.organizationTypeController,
                    label: 'Organization Type',
                    icon: Icons.category,
                    validator: (value) => value?.isEmpty ?? true
                        ? 'Organization type is required'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.organizationInitialController,
                    label: 'Organization Initial',
                    icon: Icons.abc,
                    validator: (value) => value?.isEmpty ?? true
                        ? 'Organization initial is required'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Login Credentials'),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.usernameController,
                    label: 'Username',
                    icon: Icons.account_circle,
                    validator: (value) =>
                    value?.isEmpty ?? true ? 'Username is required' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: provider.passwordController,
                    label: 'Password',
                    icon: Icons.lock,
                    obscureText: !provider.showPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        provider.showPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: provider.togglePasswordVisibility,
                    ),
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Password is required';
                      if (value!.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: size.width,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: provider.isLoading
                          ? null
                          : () => provider.submitForm(context, _formKey),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                      child: provider.isLoading
                          ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                          : const Text(
                        'Add Staff',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColor.primary,
      ),
    );
  }

  Widget _buildRoleDropdown(AddStaffProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonFormField<String>(
        value: provider.selectedRole,
        decoration: InputDecoration(
          labelText: 'Role',
          prefixIcon: Icon(Icons.admin_panel_settings, color: AppColor.primary),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColor.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        items: const [
          DropdownMenuItem(
            value: 'Admin',
            child: Text('Admin'),
          ),
          DropdownMenuItem(
            value: 'Staff',
            child: Text('Staff'),
          ),
        ],
        onChanged: (value) {
          provider.setRole(value);
        },
        validator: (value) => value == null ? 'Role is required' : null,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColor.primary),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColor.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}
