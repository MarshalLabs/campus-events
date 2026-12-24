import '../../l10n/l10n.dart';
import 'failure.dart';

/// What happened, and what to do next.
String failureText(L10n l, Object error) {
  final kind = error is Failure ? error.kind : FailureKind.unknown;
  return switch (kind) {
    FailureKind.offline => l.errOffline,
    FailureKind.emailNotAllowed => l.errEmailNotAllowed,
    FailureKind.codeWrong => l.errCodeWrong,
    FailureKind.tooManyTries => l.errTooManyTries,
    FailureKind.notAllowed => l.errNotAllowed,
    FailureKind.signedOut => l.errSignedOut,
    FailureKind.duplicate => l.errDuplicate,
    FailureKind.unknown => l.errUnknown,
    FailureKind.studentsOnly => l.errStudentsOnly,
    FailureKind.profileIncomplete => l.errProfileIncomplete,
    FailureKind.eventNotOpen => l.errEventNotOpen,
    FailureKind.eventEnded => l.errEventEnded,
    FailureKind.wrongSource => l.errWrongSource,
    FailureKind.alreadyAttended => l.errAlreadyAttended,
    FailureKind.notRegistered => l.errNotRegistered,
    FailureKind.tokenInvalid => l.errTokenInvalid,
    FailureKind.tokenExpired => l.errTokenExpired,
    FailureKind.checkInNotOpen => l.errCheckInNotOpen,
    FailureKind.checkInClosed => l.errCheckInClosed,
    FailureKind.alreadyCheckedIn => l.errAlreadyCheckedIn,
    FailureKind.locationRequired => l.errLocationRequired,
    FailureKind.tooFar => l.errTooFar,
    FailureKind.studentNotFound => l.errStudentNotFound,
    FailureKind.cannotCheckInSelf => l.errCannotCheckInSelf,
    FailureKind.reasonRequired => l.errReasonRequired,
    FailureKind.pointsRequired => l.errPointsRequired,
    FailureKind.pointsLocked => l.errPointsLocked,
    FailureKind.capacityBelowRegistered => l.errCapacityBelowRegistered,
    FailureKind.eventIsClosed => l.errEventIsClosed,
    FailureKind.eventHasAttendance => l.errEventHasAttendance,
    FailureKind.registrationTypeLocked => l.errRegistrationTypeLocked,
    FailureKind.placeRequired => l.errPlaceRequired,
    FailureKind.facultyRequired => l.errFacultyRequired,
    FailureKind.eventInPast => l.errEventInPast,
    FailureKind.cannotReviewOwnEvent => l.errCannotReviewOwnEvent,
    FailureKind.wrongStatus => l.errWrongStatus,
    FailureKind.alreadyReversed => l.errAlreadyReversed,
    FailureKind.userNotFound => l.errUserNotFound,
    FailureKind.onlySuperAdminMovesClubs => l.errOnlySuperAdminMovesClubs,
    FailureKind.cannotRemoveSelf => l.errCannotRemoveSelf,
  };
}
