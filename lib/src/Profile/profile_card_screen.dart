import 'package:flutter/material.dart';
import 'package:hrms/constant/app_colors.dart';
import 'package:provider/provider.dart';
import 'profile_card_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hrms/core/routes.dart';

class ProfileScreen extends StatelessWidget {
  final String? employeeId;
  final String? username;

  const ProfileScreen({
    Key? key,
    this.employeeId,
    this.username,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _ProfileCardScreenContent(
      employeeId: employeeId,
      username: username,
    );
  }
}

class _ProfileCardScreenContent extends StatefulWidget {
  final String? employeeId;
  final String? username;

  const _ProfileCardScreenContent({
    Key? key,
    this.employeeId,
    this.username,
  }) : super(key: key);

  @override
  State<_ProfileCardScreenContent> createState() => _ProfileCardScreenContentState();
}

class _ProfileCardScreenContentState extends State<_ProfileCardScreenContent> {
  String? _loggedInDocId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ProfileCardProvider>(context, listen: false);

      // Fetch staff data based on provided identifier
      if (widget.employeeId != null) {
        provider.fetchStaffData(widget.employeeId!, byEmployeeId: true);
      } else if (widget.username != null) {
        provider.fetchStaffData(widget.username!, byEmployeeId: false);
      }
      _loadLoggedInId();
    });
  }

  Future<void> _loadLoggedInId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('loggedInStaffId');
    if (mounted) {
      setState(() {
        _loggedInDocId = id;
      });
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('loggedInStaffId');
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // If logged in user, use StreamBuilder WITHOUT provider listener
    if (_loggedInDocId != null) {
      return Consumer<ProfileCardProvider>(
        builder: (context, provider, child) {
          return StreamBuilder(
            stream: provider.streamStaffData(_loggedInDocId!),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              // Update provider silently without notifyListeners during build
              if (snapshot.hasData) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    provider.updateFromSnapshotSilent(snapshot.data!);
                  }
                });
              }

              return _buildScaffold(provider, size);
            },
          );
        },
      );
    }

    // For non-logged-in user profile view
    return Consumer<ProfileCardProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Scaffold(
            backgroundColor: Colors.grey[100],
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        return _buildScaffold(provider, size);
      },
    );
  }

  Scaffold _buildScaffold(ProfileCardProvider provider, Size size) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColor.primary,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Profile Card
                Container(
                  width: size.width,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColor.secondary,
                        AppColor.primary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Digital ID',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'DIGITAL ID • ${provider.organizationName}',
                              style: TextStyle(
                                color: Colors.grey[300],
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Organization Badge
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E88A8),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                provider.organizationInitial,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  provider.organizationName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  provider.organizationType,
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        // Profile Image
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF1E88A8),
                                width: 4,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 60,
                              backgroundColor: const Color(0xFFFF9F40),
                              backgroundImage: provider.profileImageUrl != null
                                  ? NetworkImage(provider.profileImageUrl!)
                                  : null,
                              child: provider.profileImageUrl == null
                                  ? const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.black87,
                              )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Name and ID
                        Center(
                          child: Column(
                            children: [
                              Text(
                                provider.staffName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${provider.designation} - ${provider.employeeId}',
                                style: TextStyle(
                                  color: Colors.grey[300],
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Contact Details Card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              _buildInfoRow('Email', provider.email),
                              const SizedBox(height: 16),
                              _buildInfoRow('Phone', provider.phone),
                              const SizedBox(height: 16),
                              _buildInfoRow('Department', provider.department),
                              const SizedBox(height: 16),
                              _buildInfoRow('Location', provider.location),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Share Button
                SizedBox(
                  width: size.width,
                  child: OutlinedButton.icon(
                    onPressed: () => provider.shareProfile(context),
                    icon: const Icon(
                      Icons.share,
                      color: Color(0xFF1E88A8),
                    ),
                    label: const Text(
                      'Share',
                      style: TextStyle(
                        color: Color(0xFF1E88A8),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(
                        color: Color(0xFF1E88A8),
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[300],
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}