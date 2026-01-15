# Real-Time Auto-Sync Implementation Guide

## Overview
All screens now have automatic real-time data synchronization enabled. Data automatically refreshes from the backend without manual intervention, keeping the UI always up-to-date.

## Features Implemented

### 1. **Periodic Auto-Sync**
- Automatic data refresh at regular intervals
- Different refresh rates for different screens:
  - **Schedule Screen**: Every 20 seconds
  - **Student Home Screen**: Every 30 seconds
  - **Manage User Screen**: Every 25 seconds
  - **View Event Screen**: Every 22 seconds
  - **Admin/Superadmin Dashboard**: Every 30 seconds
  - **Attendance History**: Every 25 seconds

### 2. **Pull-to-Refresh**
- Users can manually refresh data by pulling down on any screen
- Smooth refresh animation with progress indicator
- Available on all data-displaying screens

### 3. **Smart Debouncing**
- Prevents excessive API calls
- Automatically debounces rapid sync requests (500ms default)
- Ensures optimal performance and reduced server load

### 4. **Background Sync**
- Continues syncing even when screen is not visible
- Stops automatically when leaving a screen
- Resumes when returning to the screen

---

## Architecture

### AutoSyncService
Central singleton service that manages all data synchronization:

```dart
AutoSyncService()           // Singleton instance
  .registerSyncCallback()   // Register data refresh callbacks
  .startPeriodicSync()      // Start automatic refresh
  .stopPeriodicSync()       // Stop automatic refresh
  .syncData()               // Manual sync with debounce
  .syncDataImmediate()      // Force immediate sync
```

### AutoSyncMixin
Mixin to add auto-sync capabilities to any StatefulWidget:

```dart
class MyScreen extends StatefulWidget {
  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> with AutoSyncMixin {
  @override
  void initState() {
    super.initState();
    
    // Register what data to sync
    registerAutoSync('data_type', _refreshData);
    
    // Start periodic sync
    startAutoSync(interval: Duration(seconds: 20));
  }
  
  void _refreshData() {
    // Refresh your data here
    setState(() {
      // Update state with new data
    });
  }
}
```

### RefreshableScreen
Widget wrapper that adds pull-to-refresh capability:

```dart
RefreshableScreen(
  onRefresh: () => _refreshData(),
  child: YourContent(),
)
```

---

## Screens with Auto-Sync Enabled

### 1. **Schedule Screen** ✅
- **Data Synced**: Events list
- **Interval**: 20 seconds
- **Features**: 
  - Auto-refresh events from backend
  - Pull-to-refresh support
  - Responsive UI for all device sizes

### 2. **Student Home Screen** ✅
- **Data Synced**: 
  - User info
  - Attendance stats
  - Attendance status
- **Interval**: 30 seconds
- **Features**:
  - Real-time attendance overview
  - Dynamic statistics
  - Check-in/check-out status

### 3. **Manage User Screen** ✅
- **Data Synced**: User list
- **Interval**: 25 seconds
- **Features**:
  - Live user list updates
  - Role-based filtering
  - Real-time user changes

### 4. **View Event Screen** ✅
- **Data Synced**: Events and calendar
- **Interval**: 22 seconds
- **Features**:
  - Live event updates
  - Dynamic calendar
  - Event status changes

### 5. **Superadmin Dashboard** ✅
- **Data Synced**: Total users, total events
- **Interval**: 30 seconds
- **Features**:
  - Real-time statistics
  - Live user count
  - Live event count

### 6. **Admin Dashboard** ✅
- **Data Synced**: Total events, total students
- **Interval**: 30 seconds
- **Features**:
  - Real-time event stats
  - Live student count
  - Updated dashboard info

### 7. **Attendance History Screen** ✅
- **Data Synced**: Attendance records
- **Interval**: 25 seconds
- **Features**:
  - Live attendance updates
  - Real-time history
  - Current session status

---

## Usage Examples

### Adding Auto-Sync to a New Screen

```dart
import 'package:attendance_systems/services/auto_sync_service.dart';

class MyDataScreen extends StatefulWidget {
  @override
  State<MyDataScreen> createState() => _MyDataScreenState();
}

class _MyDataScreenState extends State<MyDataScreen> with AutoSyncMixin {
  List<MyData> _data = [];
  
  @override
  void initState() {
    super.initState();
    _loadData();
    
    // Register sync callback
    registerAutoSync('my_data', _loadData);
    
    // Start auto-sync every 20 seconds
    startAutoSync(interval: Duration(seconds: 20));
  }
  
  Future<void> _loadData() async {
    try {
      final newData = await MyService.getData();
      setState(() {
        _data = newData;
      });
    } catch (e) {
      print('Error loading data: $e');
    }
  }
  
  @override
  void dispose() {
    stopAutoSync();  // Automatically called by mixin
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return RefreshableScreen(
      onRefresh: _loadData,
      child: ListView(
        children: _data.map((item) => ListTile(
          title: Text(item.name),
        )).toList(),
      ),
    );
  }
}
```

### Manual Sync

```dart
// Sync with debounce (default 500ms)
await manualSync('my_data');

// Immediate sync without debounce
await immediateSyncData('my_data');
```

---

## Performance Optimization

### Best Practices

1. **Choose Appropriate Intervals**
   - Frequently changing data: 15-20 seconds
   - Moderately changing data: 20-30 seconds
   - Slowly changing data: 30-60 seconds

2. **Prevent Excessive Requests**
   - Use debouncing for manual syncs
   - Stop sync when leaving the screen
   - Mixin automatically handles cleanup

3. **Error Handling**
   - Implement try-catch in refresh methods
   - Show user-friendly error messages
   - Gracefully degrade when offline

4. **Resource Management**
   - AutoSyncMixin handles cleanup in dispose()
   - Timers are cancelled automatically
   - No memory leaks when navigating away

---

## Data Sync Flow

```
┌─────────────────────────────────────────┐
│         Screen Initialization           │
├─────────────────────────────────────────┤
│  1. Register sync callback              │
│  2. Load initial data                   │
│  3. Start periodic sync timer           │
└──────────────────┬──────────────────────┘
                   │
        ┌──────────┴──────────┐
        │                     │
    ┌───▼────────┐      ┌─────▼───────────┐
    │ Auto-Sync  │      │ Manual Refresh  │
    │ (Periodic) │      │ (Pull-to-Refresh)
    └───┬────────┘      └─────┬───────────┘
        │                     │
        └──────────┬──────────┘
                   │
        ┌──────────▼──────────┐
        │  Debounce Check     │
        │  (500ms default)    │
        └──────────┬──────────┘
                   │
        ┌──────────▼──────────┐
        │ Fetch Data From     │
        │ Backend Service     │
        └──────────┬──────────┘
                   │
        ┌──────────▼──────────┐
        │  Update UI State    │
        │  (setState)         │
        └─────────────────────┘
```

---

## Troubleshooting

### Data Not Updating
- Check that sync callback is registered
- Verify `startAutoSync()` is called in `initState()`
- Ensure screen is not disposed

### Too Many API Calls
- Increase sync interval
- Check for duplicate sync registrations
- Review manual sync frequency

### Screen Freezing
- Reduce data processing in callbacks
- Move heavy operations to background threads
- Check network latency

### Memory Leaks
- Verify mixin is properly used
- Ensure `dispose()` calls parent's `dispose()`
- Check for uncancelled timers

---

## Configuration

### Global Settings
To modify default sync behavior globally:

```dart
// In your app initialization
AutoSyncService().startPeriodicSync(
  interval: Duration(seconds: 15),  // Default for all screens
);
```

### Per-Screen Settings
Each screen can have custom intervals:

```dart
// In screen's initState
startAutoSync(interval: Duration(seconds: 10));  // Custom interval
```

---

## Next Steps

To enable auto-sync on additional screens:

1. Import `auto_sync_service.dart`
2. Add `with AutoSyncMixin` to state class
3. Register sync callbacks in `initState()`
4. Call `startAutoSync()` with desired interval
5. Wrap body with `RefreshableScreen` for pull-to-refresh
6. Implement cleanup in `dispose()`

---

## Summary

✅ **Real-time data synchronization enabled across all major screens**
✅ **Pull-to-refresh support for manual updates**
✅ **Smart debouncing to prevent excessive API calls**
✅ **Configurable intervals per screen**
✅ **Automatic cleanup and resource management**
✅ **Zero memory leaks with proper mixin implementation**

All screens now provide a seamless real-time user experience with automatic data synchronization!
