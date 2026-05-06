import 'package:hive_flutter/hive_flutter.dart';
import '../models/event_model.dart';
import '../models/checkin_model.dart';
import '../models/participant_model.dart';

class HiveService {
  static const String _eventBoxName = 'events';
  static const String _checkinBoxName = 'checkins';
  static const String _participantBoxName = 'participants';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Check if adapters are registered before registering
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(EventModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ParticipantModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(CheckinModelAdapter());
    }

    await Hive.openBox<EventModel>(_eventBoxName);
    await Hive.openBox<CheckinModel>(_checkinBoxName);
    await Hive.openBox<ParticipantModel>(_participantBoxName);
  }

  static Box<EventModel> get eventBox => Hive.box<EventModel>(_eventBoxName);
  static Box<CheckinModel> get checkinBox => Hive.box<CheckinModel>(_checkinBoxName);
  static Box<ParticipantModel> get participantBox => Hive.box<ParticipantModel>(_participantBoxName);

  // Event Methods
  static Future<void> saveEvent(EventModel event) async {
    await eventBox.put(event.id, event);
  }

  static EventModel? getCurrentEvent() {
    if (eventBox.isEmpty) return null;
    return eventBox.values.first; // For simplicity, assume one active event
  }

  // Check-in Methods
  static Future<void> saveCheckin(CheckinModel checkin) async {
    await checkinBox.put(checkin.participantId, checkin);
  }

  static List<CheckinModel> getAllCheckins() {
    return checkinBox.values.toList();
  }

  static CheckinModel? getCheckin(String participantId) {
    return checkinBox.get(participantId);
  }

  // Sync Methods
  static List<CheckinModel> getUnsyncedCheckins() {
    return checkinBox.values.where((c) => !c.synced).toList();
  }

  static Future<void> markAsSynced(String participantId) async {
    final checkin = checkinBox.get(participantId);
    if (checkin != null) {
      checkin.synced = true;
      await checkin.save();
    }
  }

  static Future<void> clearAll() async {
    await eventBox.clear();
    await checkinBox.clear();
    await participantBox.clear();
  }
}
