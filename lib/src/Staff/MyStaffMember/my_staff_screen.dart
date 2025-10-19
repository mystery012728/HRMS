import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hrms/constant/app_colors.dart';
import 'package:hrms/src/Staff/AddStaff/add_staff_screen.dart';

import 'my_staff_provider.dart';

class MyStaffScreen extends StatefulWidget {
  const MyStaffScreen({Key? key}) : super(key: key);

  @override
  State<MyStaffScreen> createState() => _MyStaffScreenState();
}

class _MyStaffScreenState extends State<MyStaffScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<MyStaffProvider>().initializeStaffListener();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('My Staff'),
        backgroundColor: AppColor.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<MyStaffProvider>().refresh();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilterSection(),
          Expanded(
            child: _buildStaffList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          Consumer<MyStaffProvider>(
            builder: (context, provider, child) {
              return TextField(
                onChanged: (value) {
                  provider.updateSearchQuery(value);
                },
                decoration: InputDecoration(
                  hintText: 'Search by name, employee ID, or email...',
                  prefixIcon: Icon(Icons.search, color: AppColor.primary),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                'Filter by Role:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Admin'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Staff'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return Consumer<MyStaffProvider>(
      builder: (context, provider, child) {
        final isSelected = provider.filterRole == label;
        return FilterChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (selected) {
            provider.updateRoleFilter(label);
          },
          backgroundColor: Colors.grey[200],
          selectedColor: AppColor.primary.withOpacity(0.2),
          checkmarkColor: AppColor.primary,
          labelStyle: TextStyle(
            color: isSelected ? AppColor.primary : Colors.black87,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        );
      },
    );
  }

  Widget _buildStaffList() {
    return Consumer<MyStaffProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Center(
            child: CircularProgressIndicator(color: AppColor.primary),
          );
        }

        if (provider.error.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(
                  'Error loading staff data',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        if (provider.filteredStaff.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  provider.searchQuery.isNotEmpty || provider.filterRole != 'All'
                      ? Icons.search_off
                      : Icons.people_outline,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  provider.searchQuery.isNotEmpty || provider.filterRole != 'All'
                      ? 'No results found'
                      : 'No staff members found',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                if (provider.searchQuery.isEmpty && provider.filterRole == 'All')
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Add your first staff member',
                      style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    ),
                  ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.filteredStaff.length,
          itemBuilder: (context, index) {
            final doc = provider.filteredStaff[index];
            final data = doc.data() as Map<String, dynamic>;
            return _buildStaffCard(doc.id, data);
          },
        );
      },
    );
  }

  Widget _buildStaffCard(String docId, Map<String, dynamic> data) {
    final isActive = data['isActive'] ?? true;
    final role = data['role'] ?? 'Staff';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showStaffDetailsDialog(docId, data),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColor.primary.withOpacity(0.1),
                    child: Text(
                      (data['staffName'] ?? 'U')[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                data['staffName'] ?? 'N/A',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            _buildRoleBadge(role),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${data['employeeId'] ?? 'N/A'}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.email, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                data['email'] ?? 'N/A',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    icon: Icons.visibility,
                    label: 'View',
                    color: Colors.blue,
                    onPressed: () => _showStaffDetailsDialog(docId, data),
                  ),
                  _buildActionButton(
                    icon: Icons.edit,
                    label: 'Edit',
                    color: Colors.orange,
                    onPressed: () => _editStaff(docId, data),
                  ),
                  _buildActionButton(
                    icon: isActive ? Icons.block : Icons.check_circle,
                    label: isActive ? 'Deactivate' : 'Activate',
                    color: isActive ? Colors.red : Colors.green,
                    onPressed: () => _toggleStaffStatus(docId, isActive),
                  ),
                  _buildActionButton(
                    icon: Icons.delete,
                    label: 'Delete',
                    color: Colors.red[700]!,
                    onPressed: () => _deleteStaff(docId, data['staffName']),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    final isAdmin = role == 'Admin';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAdmin ? Colors.purple[100] : Colors.blue[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAdmin ? Icons.admin_panel_settings : Icons.person,
            size: 14,
            color: isAdmin ? Colors.purple[700] : Colors.blue[700],
          ),
          const SizedBox(width: 4),
          Text(
            role,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isAdmin ? Colors.purple[700] : Colors.blue[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStaffDetailsDialog(String docId, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.person, color: AppColor.primary),
            const SizedBox(width: 8),
            const Text('Staff Details'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Name', data['staffName']),
              _buildDetailRow('Employee ID', data['employeeId']),
              _buildDetailRow('Designation', data['designation']),
              _buildDetailRow('Role', data['role']),
              _buildDetailRow('Email', data['email']),
              _buildDetailRow('Phone', data['phone']),
              _buildDetailRow('Department', data['department']),
              _buildDetailRow('Location', data['location']),
              _buildDetailRow('Organization', data['organizationName']),
              _buildDetailRow('Org Type', data['organizationType']),
              _buildDetailRow('Username', data['username']),
              _buildDetailRow(
                'Status',
                (data['isActive'] ?? true) ? 'Active' : 'Inactive',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? 'N/A',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _editStaff(String docId, Map<String, dynamic> data) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Edit functionality - Create edit_staff_screen.dart'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _toggleStaffStatus(String docId, bool currentStatus) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(currentStatus ? 'Deactivate Staff' : 'Activate Staff'),
        content: Text(
          currentStatus
              ? 'Are you sure you want to deactivate this staff member?'
              : 'Are you sure you want to activate this staff member?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await context.read<MyStaffProvider>().toggleStaffStatus(docId, currentStatus);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        currentStatus
                            ? 'Staff deactivated successfully'
                            : 'Staff activated successfully',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: currentStatus ? Colors.red : Colors.green,
            ),
            child: Text(currentStatus ? 'Deactivate' : 'Activate'),
          ),
        ],
      ),
    );
  }

  void _deleteStaff(String docId, String? staffName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Staff'),
        content: Text(
          'Are you sure you want to permanently delete ${staffName ?? 'this staff member'}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await context.read<MyStaffProvider>().deleteStaff(docId);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Staff deleted successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}