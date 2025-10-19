import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hrms/constant/app_colors.dart';
import 'package:hrms/src/Staff/AddStaff/add_staff_screen.dart';
import 'package:hrms/src/Staff/MyStaffMember/my_staff_screen.dart';

class ManageStaffScreen extends StatefulWidget {
  const ManageStaffScreen({Key? key}) : super(key: key);

  @override
  State<ManageStaffScreen> createState() => _ManageStaffScreenState();
}

class _ManageStaffScreenState extends State<ManageStaffScreen>
    with SingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColor.primary,
              AppColor.primary.withOpacity(0.8),
              Colors.white,
            ],
            stops: const [0.0, 0.3, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStatsSection(),
                          const SizedBox(height: 30),
                          _buildSectionTitle('Staff Operations'),
                          const SizedBox(height: 16),
                          _buildMenuGrid(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Staff Management',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Manage your team efficiently',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('staff').snapshots(),
      builder: (context, snapshot) {
        int totalStaff = 0;
        int activeStaff = 0;
        int adminCount = 0;
        int staffCount = 0;

        if (snapshot.hasData) {
          final docs = snapshot.data!.docs;
          totalStaff = docs.length;
          activeStaff = docs.where((doc) => doc['isActive'] == true).length;
          adminCount = docs.where((doc) => doc['role'] == 'Admin').length;
          staffCount = docs.where((doc) => doc['role'] == 'Staff').length;
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColor.primary.withOpacity(0.1),
                AppColor.primary.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColor.primary.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bar_chart, color: AppColor.primary, size: 24),
                  const SizedBox(width: 8),
                  const Text(
                    'Quick Stats',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Total Staff',
                      totalStaff.toString(),
                      Icons.people,
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      'Active',
                      activeStaff.toString(),
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Admins',
                      adminCount.toString(),
                      Icons.admin_panel_settings,
                      Colors.purple,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      'Staff',
                      staffCount.toString(),
                      Icons.person,
                      Colors.orange,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: AppColor.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuGrid() {
    final menuItems = [
      MenuItemData(
        title: 'Add New Staff',
        subtitle: 'Register new team member',
        icon: Icons.person_add,
        gradient: [Colors.blue[400]!, Colors.blue[600]!],
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddStaffScreen(),
            ),
          );
        },
      ),
      MenuItemData(
        title: 'My Staff Members',
        subtitle: 'View all staff list',
        icon: Icons.groups,
        gradient: [Colors.green[400]!, Colors.green[600]!],
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const MyStaffScreen(),
            ),
          );
        },
      ),
      MenuItemData(
        title: 'Staff Attendance',
        subtitle: 'Track daily attendance',
        icon: Icons.calendar_today,
        gradient: [Colors.purple[400]!, Colors.purple[600]!],
        onTap: () {
          _showComingSoonDialog('Staff Attendance');
        },
      ),
      MenuItemData(
        title: 'Add Holidays',
        subtitle: 'Manage holiday calendar',
        icon: Icons.event_available,
        gradient: [Colors.orange[400]!, Colors.orange[600]!],
        onTap: () {
          _showComingSoonDialog('Add Holidays');
        },
      ),
      MenuItemData(
        title: 'Leave Requests',
        subtitle: 'Approve or reject leaves',
        icon: Icons.pending_actions,
        gradient: [Colors.teal[400]!, Colors.teal[600]!],
        onTap: () {
          _showComingSoonDialog('Leave Requests');
        },
      ),
      MenuItemData(
        title: 'Staff Roles',
        subtitle: 'Manage roles & permissions',
        icon: Icons.security,
        gradient: [Colors.indigo[400]!, Colors.indigo[600]!],
        onTap: () {
          _showComingSoonDialog('Staff Roles');
        },
      ),
      MenuItemData(
        title: 'Staff Departments',
        subtitle: 'Organize by departments',
        icon: Icons.business,
        gradient: [Colors.cyan[400]!, Colors.cyan[600]!],
        onTap: () {
          _showComingSoonDialog('Staff Departments');
        },
      ),
      MenuItemData(
        title: 'Payroll Management',
        subtitle: 'Manage salaries & payments',
        icon: Icons.account_balance_wallet,
        gradient: [Colors.pink[400]!, Colors.pink[600]!],
        onTap: () {
          _showComingSoonDialog('Payroll Management');
        },
      ),
      MenuItemData(
        title: 'Performance Review',
        subtitle: 'Evaluate staff performance',
        icon: Icons.star_rate,
        gradient: [Colors.amber[400]!, Colors.amber[600]!],
        onTap: () {
          _showComingSoonDialog('Performance Review');
        },
      ),
      MenuItemData(
        title: 'Staff Documents',
        subtitle: 'Manage important documents',
        icon: Icons.folder_shared,
        gradient: [Colors.brown[400]!, Colors.brown[600]!],
        onTap: () {
          _showComingSoonDialog('Staff Documents');
        },
      ),
      MenuItemData(
        title: 'Work Schedule',
        subtitle: 'Create & manage shifts',
        icon: Icons.schedule,
        gradient: [Colors.deepPurple[400]!, Colors.deepPurple[600]!],
        onTap: () {
          _showComingSoonDialog('Work Schedule');
        },
      ),
      MenuItemData(
        title: 'Staff Reports',
        subtitle: 'Generate detailed reports',
        icon: Icons.assessment,
        gradient: [Colors.red[400]!, Colors.red[600]!],
        onTap: () {
          _showComingSoonDialog('Staff Reports');
        },
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: menuItems.length,
      itemBuilder: (context, index) {
        return _buildAnimatedMenuCard(menuItems[index], index);
      },
    );
  }

  Widget _buildAnimatedMenuCard(MenuItemData item, int index) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        // Calculate staggered animation with proper clamping
        final delay = (index * 0.05).clamp(0.0, 0.8);
        final animationProgress = _animationController.value;

        // Ensure values are always between 0.0 and 1.0
        double normalizedValue = 0.0;
        if (animationProgress > delay) {
          final range = 1.0 - delay;
          if (range > 0) {
            normalizedValue = ((animationProgress - delay) / range).clamp(0.0, 1.0);
          }
        }

        // Apply curve and ensure final value is also clamped
        final curvedValue = Curves.easeOutBack.transform(normalizedValue).clamp(0.0, 1.0);

        return Transform.scale(
          scale: curvedValue,
          child: Opacity(
            opacity: curvedValue,
            child: child,
          ),
        );
      },
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: item.gradient,
            ),
            boxShadow: [
              BoxShadow(
                color: item.gradient[0].withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Open',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white.withOpacity(0.9),
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showComingSoonDialog(String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: AppColor.primary),
            const SizedBox(width: 8),
            const Text('Coming Soon'),
          ],
        ),
        content: Text(
          '$feature feature will be available soon!',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: TextStyle(
                color: AppColor.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MenuItemData {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  MenuItemData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });
}
