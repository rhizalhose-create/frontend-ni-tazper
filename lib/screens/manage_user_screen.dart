import 'package:flutter/material.dart';
import 'package:attendance_systems/widgets/custom_top_navbar.dart';
import 'package:attendance_systems/widgets/custom_bottom_navbar.dart';
import 'package:attendance_systems/services/user_session.dart';
import 'package:attendance_systems/services/user_service.dart';
import 'package:attendance_systems/services/navigation_service.dart';
import 'package:attendance_systems/services/auto_sync_service.dart';
import 'dart:math';

class ManageUserScreen extends StatefulWidget {
  const ManageUserScreen({super.key});

  @override
  State<ManageUserScreen> createState() => _ManageUserScreenState();
}

class _ManageUserScreenState extends State<ManageUserScreen>
    with AutoSyncMixin {
  int _currentIndex = 2;
  late String _selectedRole;
  List<UserRecord> allUsers = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    // Only superadmin can access this screen
    _selectedRole = 'All';
    print('🎬 ManageUserScreen initState - Loading users...');
    _loadUsers();

    // Register sync callback for users
    registerAutoSync('users', _loadUsers);

    // Start auto-sync (refresh every 25 seconds)
    startAutoSync(interval: const Duration(seconds: 25));
  }

  Future<void> _loadUsers() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      print('📡 Loading users...');

      // Debug: Check if token exists
      final token = await UserSession.getToken();
      print('🔐 Token exists: ${token != null && token.isNotEmpty}');
      if (token != null) {
        print('🔐 Token length: ${token.length}');
        print(
          '🔐 Token preview: ${token.substring(0, min(20, token.length))}...',
        );
      }

      // Check user role
      final currentUserRole = UserSession.getUserRole();
      print('👤 Current user role: $currentUserRole');

      // Only superadmin and admin can access this screen
      if (currentUserRole != 'superadmin' && currentUserRole != 'admin') {
        setState(() {
          errorMessage =
              'Access Denied: Only superadmin and admin can manage users. Your role: $currentUserRole';
          isLoading = false;
        });
        print('⛔ Permission denied: User is $currentUserRole');
        return;
      }

      final response = await UserService.getAllUsers();

      // Filter users based on current user role
      List<UserRecord> filteredList = response.users;

      print('📊 Total users from API: ${response.users.length}');
      print('📊 User roles breakdown:');
      final roleCount = <String, int>{};
      for (var user in response.users) {
        final role = user.role.toLowerCase();
        roleCount[role] = (roleCount[role] ?? 0) + 1;
      }
      roleCount.forEach((role, count) {
        print('   - $role: $count');
      });

      if (currentUserRole == 'admin') {
        // Admin can only see students
        filteredList = response.users
            .where((user) => user.role.toLowerCase() == 'student')
            .toList();
        print('🔒 Admin view: Filtered to ${filteredList.length} students');
      } else if (currentUserRole == 'superadmin') {
        // Superadmin can see ALL users
        filteredList = response.users;
        print(
          '👑 Superadmin view: Showing ${filteredList.length} total users (all roles)',
        );
      }

      print('✅ Users loaded: ${filteredList.length} total');

      setState(() {
        allUsers = filteredList;
        isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading users: $e');
      print('❌ Error type: ${e.runtimeType}');
      setState(() {
        errorMessage = 'Error loading users: $e';
        isLoading = false;
      });
    }
  }

  List<UserRecord> get filteredUsers {
    final currentUserRole = UserSession.getUserRole();
    print(
      '🔍 Filtering users - Current role: $currentUserRole, Selected filter: $_selectedRole',
    );
    print('🔍 All users count: ${allUsers.length}');

    if (_selectedRole == 'All') {
      print('🔍 Returning all users: ${allUsers.length}');
      return allUsers;
    }

    final filtered = allUsers.where((user) {
      final userRole = user.role.toLowerCase();
      final selectedRoleLower = _selectedRole.toLowerCase();
      print('   Comparing: "$userRole" == "$selectedRoleLower"');
      return userRole == selectedRoleLower;
    }).toList();

    print(
      '🔍 Filtered result: ${filtered.length} users with role "$_selectedRole"',
    );
    return filtered;
  }

  List<String> _buildRoleFilterOptions() {
    final currentUserRole = UserSession.getUserRole();

    // Superadmin can filter by all roles
    if (currentUserRole == 'superadmin') {
      return ['All', 'Superadmin', 'Admin', 'Student'];
    }

    // Admin can only see students
    if (currentUserRole == 'admin') {
      return ['All', 'Student'];
    }

    // Default (no access)
    return ['All'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomTopNavbar(
        title: 'Manage Users',
        subtitle: 'View and manage system users',
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade600, Colors.blue.shade900],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Filter Section
              Container(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _buildRoleFilterOptions()
                        .map(
                          (role) => GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedRole = role;
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedRole == role
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _selectedRole == role
                                      ? Colors.transparent
                                      : Colors.white.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                role,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedRole == role
                                      ? Colors.blue.shade600
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),

              // Users List or Loading/Error
              Expanded(
                child: isLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(
                              color: Colors.white,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Loading users...',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      )
                    : errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red.shade300,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error loading users',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              errorMessage ?? 'Unknown error',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadUsers,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : filteredUsers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              color: Colors.white.withOpacity(0.5),
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No users found',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = filteredUsers[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${user.firstName} ${user.lastName}',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.blue.shade700,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              user.email,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'ID: ${user.studentId}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey.shade500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade100,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          user.emailVerified
                                              ? 'Verified'
                                              : 'Pending',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: user.emailVerified
                                                ? Colors.green.shade700
                                                : Colors.orange.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.shade50,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          user.role,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.blue.shade600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '${user.course}${user.department != null && user.department!.isNotEmpty ? ' - ${user.department}' : ''}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade600,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            _showEditUserDialog(user);
                                          },
                                          icon: const Icon(
                                            Icons.edit,
                                            size: 16,
                                          ),
                                          label: const Text('Edit'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.blue.shade600,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          if (index == 0) {
            // Dashboard
            NavigationService.navigateToDashboard(context);
          } else if (index == 1) {
            // Events
            NavigationService.navigateToEvents(context);
          } else if (index == 3) {
            // Logout
            NavigationService.handleLogout(context);
          }
          // index == 2 is Users, already on this screen
        },
        items: [
          BottomNavbarItem(icon: Icons.dashboard, label: 'Dashboard'),
          BottomNavbarItem(icon: Icons.event_note, label: 'Events'),
          BottomNavbarItem(icon: Icons.group, label: 'Users'),
          BottomNavbarItem(icon: Icons.logout, label: 'Logout'),
        ],
      ),
    );
  }

  void _showEditUserDialog(UserRecord user) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with gradient
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade600, Colors.blue.shade400],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 24,
                ),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: const Icon(
                        Icons.person_outline,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'User Details',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${user.firstName} ${user.lastName}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Content - Scrollable
              Flexible(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildDetailRow('Email', user.email),
                        const SizedBox(height: 12),
                        _buildDetailRow('Student ID', user.studentId),
                        const SizedBox(height: 12),
                        _buildDetailRow('First Name', user.firstName),
                        const SizedBox(height: 12),
                        _buildDetailRow('Last Name', user.lastName),
                        if (user.middleName != null &&
                            user.middleName!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('Middle Name', user.middleName!),
                        ],
                        if (user.course != null && user.course!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('Course', user.course!),
                        ],
                        if (user.department != null &&
                            user.department!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('Department', user.department!),
                        ],
                        if (user.college != null &&
                            user.college!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('College', user.college!),
                        ],
                        if (user.yearLevel != null &&
                            user.yearLevel!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('Year Level', user.yearLevel!),
                        ],
                        if (user.section != null &&
                            user.section!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('Section', user.section!),
                        ],
                        if (user.contactNumber != null &&
                            user.contactNumber!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'Contact Number',
                            user.contactNumber!,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              // Footer with button
              Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.blue.shade100)),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 24,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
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

  Widget _buildDetailRow(String label, String value) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.blue.shade200.withOpacity(0.4),
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(
              Icons.info_outline,
              size: 16,
              color: Colors.blue.shade600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade600,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
