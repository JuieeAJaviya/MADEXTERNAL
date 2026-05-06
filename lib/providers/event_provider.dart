import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/event_model.dart';
import '../services/hive_service.dart';

final eventProvider = StateNotifierProvider<EventNotifier, EventModel?>((ref) {
  return EventNotifier();
});

class EventNotifier extends StateNotifier<EventModel?> {
  EventNotifier() : super(HiveService.getCurrentEvent());

  Future<void> saveEvent(EventModel event) async {
    await HiveService.saveEvent(event);
    state = event;
  }

  void clearEvent() {
    state = null;
  }
}
