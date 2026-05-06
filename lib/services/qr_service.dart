class QrService {
  /// Validates if the scanned QR code is in the expected format.
  /// For this example, we expect the QR code to contain just the Participant ID,
  /// or a JSON string like {"id": "P123", "name": "John Doe"}.
  static String? extractParticipantId(String rawData) {
    if (rawData.isEmpty) return null;
    
    // If it's a JSON string, try to parse it (simplified for practical exam)
    if (rawData.contains('id":')) {
      try {
        // Very basic extraction for demo purposes without adding extra json packages
        final idMatch = RegExp(r'"id"\s*:\s*"([^"]+)"').firstMatch(rawData);
        if (idMatch != null) {
          return idMatch.group(1);
        }
      } catch (e) {
        return null;
      }
    }
    
    // Otherwise, assume the raw data is the ID itself
    return rawData.trim();
  }
}
