import 'package:flutter/material.dart';
import 'package:attendance_systems/widgets/custom_bottom_navbar.dart';
import 'package:attendance_systems/widgets/custom_top_navbar.dart';
import 'package:attendance_systems/screens/create_event_screen.dart';
import 'package:attendance_systems/services/statistics_service.dart';
import 'package:attendance_systems/services/event_service.dart';
import 'package:attendance_systems/services/user_service.dart';
import 'package:attendance_systems/services/navigation_service.dart';
import 'package:attendance_systems/services/auto_sync_service.dart';
import 'package:attendance_systems/theme/app_theme.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with AutoSyncMixin {
  int _currentIndex = 0;
  int _totalEvents = 0;
  int _totalStudents = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = 0; // Always start on dashboard
    _loadTotalEvents();
    _loadTotalStudents();

    // Register sync callbacks for dashboard data
    registerAutoSync('admin_dashboard', _loadTotalEvents);
    registerAutoSync('total_students', _loadTotalStudents);

    // Start auto-sync (refresh every 30 seconds)
    startAutoSync(interval: const Duration(seconds: 30));
    print('🚀 Admin Dashboard: Auto-sync started (30 sec interval)');
  }

  Future<void> _loadTotalEvents() async {
    try {
      final response = await EventService.getAllEvents();
      setState(() {
        _totalEvents = response.count > 0
            ? response.count
            : response.events.length;
      });
      print('✅ Synced - Total Events: $_totalEvents');
    } catch (e) {
      print('⚠️  Error loading total events: $e');
    }
  }

  Future<void> _loadTotalStudents() async {
    try {
      // Fetch from admin users endpoint for real-time student count
      final response = await UserService.getAllUsers();
      // Filter only students
      final studentCount = response.users
          .where((user) => user.role.toLowerCase() == 'student')
          .length;
      setState(() {
        _totalStudents = studentCount;
      });
      print('✅ Synced - Total Students: $_totalStudents from /admin/users');
    } catch (e) {
      print('⚠️  Error loading total students: $e');
      // Fallback to statistics service if endpoint fails
      try {
        final count = StatisticsService.getTotalStudents();
        setState(() {
          _totalStudents = count;
        });
        print(
          '✅ Fallback: Loaded $_totalStudents students from StatisticsService',
        );
      } catch (e2) {
        print('⚠️  Fallback also failed: $e2');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: CustomTopNavbar(
        title: 'Admin Dashboard',
        subtitle: 'Manage events & attendance',
        actions: [
          GestureDetector(
            onTap: () {},
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.notifications, color: Colors.blue.shade600),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.blueGradient),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Main Content
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Dashboard',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Manage & Monitor',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Icon(
                              Icons.admin_panel_settings,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // System Stats
                      Row(
                        children: [
                          Expanded(
                            child: _buildSystemStatCard(
                              title: 'Total Events',
                              value: _totalEvents.toString(),
                              icon: Icons.event,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildSystemStatCard(
                              title: 'Total Students',
                              value: _totalStudents.toString(),
                              icon: Icons.people,
                              color: Colors.cyan,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),
                      // Main Features Section
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Quick Actions',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Feature Grid
                      Row(
                        children: [
                          Expanded(
                            child: _buildFeatureCard(
                              icon: Icons.event_note,
                              title: 'Create Event',
                              subtitle: 'Add new events',
                              onTap: () {
                                NavigationService.push(
                                  context,
                                  const CreateEventScreen(),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildFeatureCard(
                              icon: Icons.group,
                              title: 'Manage User',
                              subtitle: 'Manage users',
                              onTap: () {
                                NavigationService.navigateToManageUsers(
                                  context,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildFeatureCard(
                              icon: Icons.calendar_view_day,
                              title: 'View Events',
                              subtitle: 'All events list',
                              onTap: () {
                                NavigationService.navigateToEvents(context);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          if (index == 1) {
            // Events tab
            NavigationService.navigateToEvents(context);
          } else if (index == 2) {
            // Users tab
            NavigationService.navigateToManageUsers(context);
          } else if (index == 3) {
            // Logout tab
            NavigationService.handleLogout(context);
          }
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

  Widget _buildSystemStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isFullWidth = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: isFullWidth
            ? Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Icon(icon, color: Colors.blue.shade600, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.blue.shade600,
                    size: 18,
                  ),
                ],
              )
            : Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Icon(icon, color: Colors.blue.shade600, size: 32),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }
}
