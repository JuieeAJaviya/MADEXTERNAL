import '../models/participant_model.dart';

class ParticipantService {
  /// Simulates an API call to validate a participant ID and fetch their details.
  /// For the practical exam, this returns dummy data based on the ID.
  static Future<ParticipantModel?> validateParticipant(String id) async {
    await Future.delayed(const Duration(milliseconds: 300)); // Simulate network delay
    
    // In a real app, this would query an external database.
    // Here we accept any ID starting with "P" followed by numbers.
    if (id.startsWith('P') && id.length > 1) {
      return ParticipantModel(
        id: id,
        name: 'Participant $id',
      );
    }
    
    // Some hardcoded valid IDs for testing
    final validIds = {
      '12345': 'Alice Smith',
      '67890': 'Bob Jones',
      'ADMIN': 'System Admin',
    };
    
    if (validIds.containsKey(id)) {
      return ParticipantModel(
        id: id,
        name: validIds[id]!,
      );
    }
    
    return null; // Invalid participant
  }
}
