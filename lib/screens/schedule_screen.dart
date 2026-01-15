import 'package:flutter/material.dart';
import 'package:attendance_systems/widgets/custom_top_navbar.dart';
import 'package:attendance_systems/services/event_service.dart';
import 'package:attendance_systems/services/auto_sync_service.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> with AutoSyncMixin {
  late Future<EventListResponse> _eventsFuture;

  @override
  void initState() {
    super.initState();
    _eventsFuture = EventService.getAllEvents();

    // Register sync callback for events
    registerAutoSync('events', _refreshEvents);

    // Start auto-sync (refresh every 20 seconds)
    startAutoSync(interval: const Duration(seconds: 20));
  }

  void _refreshEvents() {
    setState(() {
      _eventsFuture = EventService.getAllEvents();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;
    final isTablet = screenWidth > 600;
    final isMobile = screenWidth <= 600;
    final horizontalPadding = isMobile ? 12.0 : (isTablet ? 16.0 : 24.0);
    final verticalPadding = isMobile ? 16.0 : 20.0;

    return Scaffold(
      appBar: CustomTopNavbar(
        title: 'My Schedule',
        subtitle: 'Upcoming events',
        onLeadingPressed: () => Navigator.pop(context),
      ),
      body: RefreshableScreen(
        onRefresh: _refreshEvents,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.blue.shade50, Colors.blue.shade100],
            ),
          ),
          child: FutureBuilder<EventListResponse>(
            future: _eventsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        padding: EdgeInsets.all(isMobile ? 12 : 16),
                        child: Icon(
                          Icons.error_outline,
                          size: isMobile ? 40 : 48,
                          color: Colors.blue.shade600,
                        ),
                      ),
                      SizedBox(height: isMobile ? 12 : 16),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16 : 0,
                        ),
                        child: Text(
                          'Oops! Error loading events',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: isMobile ? 16 : 18,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: isMobile ? 6 : 8),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16 : 0,
                        ),
                        child: Text(
                          'Please try again',
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 13,
                            color: Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: isMobile ? 16 : 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _eventsFuture = EventService.getAllEvents();
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade600,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 20 : 32,
                            vertical: isMobile ? 8 : 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final eventResponse = snapshot.data;
              final events = eventResponse?.events ?? [];

              if (events.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        padding: EdgeInsets.all(isMobile ? 16 : 20),
                        child: Icon(
                          Icons.event_busy_outlined,
                          size: isMobile ? 48 : 56,
                          color: Colors.blue.shade300,
                        ),
                      ),
                      SizedBox(height: isMobile ? 16 : 20),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16 : 0,
                        ),
                        child: Text(
                          'No Events Scheduled',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: isMobile ? 18 : 22,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: isMobile ? 6 : 8),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16 : 0,
                        ),
                        child: Text(
                          'Your schedule is clear for now',
                          style: TextStyle(
                            fontSize: isMobile ? 13 : 14,
                            color: Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return SafeArea(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: verticalPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with count
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${events.length} Events',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue.shade900,
                                          fontSize: isMobile
                                              ? 18
                                              : (isTablet ? 20 : 24),
                                        ),
                                  ),
                                  SizedBox(height: isMobile ? 2 : 4),
                                  Text(
                                    'Scheduled for you',
                                    style: TextStyle(
                                      fontSize: isMobile ? 11 : 13,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.shade100.withOpacity(
                                      0.5,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              padding: EdgeInsets.all(isMobile ? 10 : 12),
                              child: Icon(
                                Icons.calendar_month,
                                color: Colors.blue.shade600,
                                size: isMobile ? 24 : 28,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isMobile ? 16 : 24),
                        // Events List or Grid
                        isDesktop && events.length > 1
                            ? _buildDesktopGrid(events, isMobile, isTablet)
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: events.length,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: isMobile ? 12 : 16,
                                    ),
                                    child: _buildEventCard(events[index]),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopGrid(
    List<EventRecord> events,
    bool isMobile,
    bool isTablet,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: events.length > 4 ? 3 : 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemCount: events.length,
      itemBuilder: (context, index) {
        return _buildEventCard(events[index]);
      },
    );
  }

  Widget _buildEventCard(EventRecord event) {
    final statusColor = _getStatusColor(event.status);
    final isUpcoming = event.status.toLowerCase() == 'upcoming';
    final isMobile = MediaQuery.of(context).size.width <= 600;
    final contentPadding = isMobile ? 14.0 : 18.0;
    final spacingBetweenDetails = isMobile ? 10.0 : 14.0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade100.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Left accent bar
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 5,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: EdgeInsets.all(contentPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Title and Status Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: isMobile ? 8 : 12),
                    Container(
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 8 : 10,
                        vertical: isMobile ? 4 : 6,
                      ),
                      child: Text(
                        event.status,
                        style: TextStyle(
                          fontSize: isMobile ? 10 : 11,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacingBetweenDetails),
                // Details grid - responsive layout
                isMobile
                    ? Column(
                        children: [
                          _buildDetailItem(
                            icon: Icons.location_on_rounded,
                            label: 'Location',
                            value: event.location,
                            isMobile: isMobile,
                          ),
                          SizedBox(height: isMobile ? 8 : 10),
                          _buildDetailItem(
                            icon: Icons.access_time_rounded,
                            label: 'Time',
                            value:
                                '${_formatTime(event.startTime)} - ${_formatTime(event.endTime)}',
                            isMobile: isMobile,
                          ),
                          SizedBox(height: isMobile ? 8 : 10),
                          _buildDetailItem(
                            icon: Icons.calendar_today_rounded,
                            label: 'Date',
                            value: _formatDateLong(event.eventDate),
                            isMobile: isMobile,
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildDetailItem(
                                  icon: Icons.location_on_rounded,
                                  label: 'Location',
                                  value: event.location,
                                  isMobile: isMobile,
                                ),
                              ),
                              SizedBox(width: isMobile ? 8 : 12),
                              Expanded(
                                child: _buildDetailItem(
                                  icon: Icons.access_time_rounded,
                                  label: 'Time',
                                  value:
                                      '${_formatTime(event.startTime)} - ${_formatTime(event.endTime)}',
                                  isMobile: isMobile,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: isMobile ? 8 : 10),
                          _buildDetailItem(
                            icon: Icons.calendar_today_rounded,
                            label: 'Date',
                            value: _formatDateLong(event.eventDate),
                            isMobile: isMobile,
                          ),
                        ],
                      ),
                // Action button for upcoming events
                if (isUpcoming) ...[
                  SizedBox(height: spacingBetweenDetails),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('✓ Marked attendance'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade600,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 10 : 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: isMobile ? 16 : 18,
                          ),
                          SizedBox(width: isMobile ? 6 : 8),
                          Text(
                            'Mark Attendance',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: isMobile ? 12 : 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    bool isMobile = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          padding: EdgeInsets.all(isMobile ? 7 : 8),
          child: Icon(
            icon,
            size: isMobile ? 14 : 16,
            color: Colors.blue.shade600,
          ),
        ),
        SizedBox(width: isMobile ? 8 : 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isMobile ? 10 : 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: isMobile ? 2 : 3),
              Text(
                value,
                style: TextStyle(
                  fontSize: isMobile ? 12 : 13,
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
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
  }

  String _formatDateLong(DateTime dateTime) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'upcoming':
        return Colors.blue.shade400;
      case 'ongoing':
        return Colors.blue.shade600;
      case 'completed':
        return Colors.blue.shade300;
      default:
        return Colors.blue.shade500;
    }
  }
}
