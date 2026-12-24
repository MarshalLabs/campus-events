import '../../events/domain/event.dart';

/// Stage A uses the first two. The university's API (Stage B) will add the rest.
enum SubmissionStatus { notSubmitted, submitted, sent, confirmed }

class Activity {
  const Activity({required this.attendanceId, required this.event, required this.checkedInAt, required this.points, required this.isReversed, required this.submission, this.reversalReason});
  final String attendanceId;
  final Event event;
  final DateTime checkedInAt;

  /// Sum of the ledger entries, so a reversed activity counts 0.
  final int points;
  final bool isReversed;
  final String? reversalReason;
  final SubmissionStatus submission;
}

int totalPoints(Iterable<Activity> list) => list.fold(0, (sum, a) => sum + a.points);

abstract interface class PointsRepository {
  Future<List<Activity>> activities();
}

/// How an activity reaches the university: paper now, an API later.
/// Stage B adds another implementation and changes nothing else.
abstract interface class PointsSubmitter {
  Future<void> submit(String attendanceId);
  Future<void> undo(String attendanceId);
}
