/// Every problem the app can explain to a person.
enum FailureKind {
  offline, emailNotAllowed, codeWrong, tooManyTries, notAllowed, signedOut, duplicate, unknown,
  // From database functions
  studentsOnly, profileIncomplete, eventNotOpen, eventEnded, wrongSource, alreadyAttended, notRegistered,
  tokenInvalid, tokenExpired, checkInNotOpen, checkInClosed, alreadyCheckedIn, locationRequired, tooFar,
  studentNotFound, cannotCheckInSelf, reasonRequired, pointsRequired, pointsLocked, capacityBelowRegistered, eventIsClosed,
  eventHasAttendance, registrationTypeLocked, placeRequired, facultyRequired, eventInPast, cannotReviewOwnEvent, wrongStatus,
  alreadyReversed, userNotFound, onlySuperAdminMovesClubs, cannotRemoveSelf,
}

class Failure implements Exception {
  const Failure(this.kind, [this.detail]);
  final FailureKind kind;
  final String? detail;

  /// Database errors use snake_case names; this turns 'token_expired' into tokenExpired.
  static FailureKind? fromCode(String code) {
    final parts = code.trim().split('_');
    final camel = parts.first + parts.skip(1).map((p) => p.isEmpty ? '' : p[0].toUpperCase() + p.substring(1)).join();
    return FailureKind.values.asNameMap()[camel];
  }

  @override
  String toString() => 'Failure(${kind.name}${detail == null ? '' : ', $detail'})';
}
