import 'package:connectivity_plus/connectivity_plus.dart';
import 'hive_service.dart';

class SyncService {
  static Future<void> syncOfflineData() async {
    final connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      return; // Offline, do nothing
    }

    final unsynced = HiveService.getUnsyncedCheckins();
    if (unsynced.isEmpty) return;

    // Simulate API call to sync data
    for (var checkin in unsynced) {
      try {
        await Future.delayed(const Duration(milliseconds: 500)); // Mock network delay
        // In a real app, you would make an HTTP POST request here.
        await HiveService.markAsSynced(checkin.participantId);
      } catch (e) {
        // Handle sync failure for this specific record
      }
    }
  }
}
