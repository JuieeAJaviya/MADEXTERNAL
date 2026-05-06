import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/checkin_model.dart';
import '../services/hive_service.dart';
import 'connectivity_provider.dart';

final checkinProvider = StateNotifierProvider<CheckinNotifier, List<CheckinModel>>((ref) {
  final isOnline = ref.watch(connectivityProvider);
  return CheckinNotifier(isOnline);
});

class CheckinNotifier extends StateNotifier<List<CheckinModel>> {
  final bool isOnline;

  CheckinNotifier(this.isOnline) : super(HiveService.getAllCheckins());

  void loadCheckins() {
    state = HiveService.getAllCheckins();
  }

  Future<String?> processCheckin(String participantId, String participantName) async {
    // 1. Check for duplicates
    if (HiveService.getCheckin(participantId) != null) {
      return 'Duplicate entry: Participant already checked in.';
    }

    // 2. Create record
    final newCheckin = CheckinModel(
      participantId: participantId,
      participantName: participantName,
      checkinTime: DateTime.now(),
      synced: isOnline, // Auto-sync if online
    );

    // 3. Save to local storage
    await HiveService.saveCheckin(newCheckin);
    
    // 4. Update state
    state = [...state, newCheckin];
    
    return null; // Success
  }
  
  List<CheckinModel> searchCheckins(String query) {
    if (query.isEmpty) return state;
    final lowerQuery = query.toLowerCase();
    return state.where((c) => 
      c.participantName.toLowerCase().contains(lowerQuery) || 
      c.participantId.toLowerCase().contains(lowerQuery)
    ).toList();
  }
}
