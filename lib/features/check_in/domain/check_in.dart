class CheckInToken {
  const CheckInToken(this.value, this.expiresAt);
  final String value;
  final DateTime expiresAt;
}

class CheckInResult {
  const CheckInResult({required this.eventId, required this.titleAr, required this.titleEn, required this.points});
  final String eventId, titleAr, titleEn;
  final int points;
  String title(String lang) => lang == 'ar' ? titleAr : titleEn;
}

abstract interface class CheckInRepository {
  /// Location is sent only when the event asks for it, and is not stored.
  Future<CheckInResult> scan(String token, {double? lat, double? lng});
  Future<CheckInToken> token(String eventId);
  Future<void> manual(String eventId, String studentNumber, String reason);

  /// Number of people checked in so far. Updates live.
  Stream<int> watchCount(String eventId);
}
