enum StartPoint { gate, faculty, parking }

/// Which drawing stands in for the photo of a step.
enum StepPicture { gate, path, building, stairs, door }

/// One instruction on the way to a place.
class RouteStep {
  const RouteStep({required this.start, required this.isStepFree, required this.position, required this.titleAr, required this.titleEn, this.textAr = '', this.textEn = '',
    this.landmarkAr, this.landmarkEn, this.photoUrl, this.picture = StepPicture.path, this.minutes, this.isVerified = false});
  final StartPoint start;
  final bool isStepFree, isVerified;
  final int position;
  final String titleAr, titleEn, textAr, textEn;
  final String? landmarkAr, landmarkEn, photoUrl;
  final StepPicture picture;
  final int? minutes;
  String title(String lang) => lang == 'ar' ? titleAr : titleEn;
  String text(String lang) => lang == 'ar' ? textAr : textEn;
  String? landmark(String lang) => lang == 'ar' ? landmarkAr : landmarkEn;
}

/// Every written route to one place. A choice without steps is never offered.
class WalkRoutes {
  const WalkRoutes(this.all, {this.toBuilding = false});
  final List<RouteStep> all;

  /// They end at the door of the building, and the hall is still to be found.
  final bool toBuilding;
  bool get isEmpty => all.isEmpty;
  List<StartPoint> get starts => [for (final s in StartPoint.values) if (all.any((x) => x.start == s)) s];
  bool hasStepFree(StartPoint start) => all.any((x) => x.start == start && x.isStepFree);
  bool hasStairs(StartPoint start) => all.any((x) => x.start == start && !x.isStepFree);

  /// The steps in order. Asks for the other kind only when that is the only one written.
  List<RouteStep> from(StartPoint start, {bool stepFree = false}) =>
      all.where((x) => x.start == start && x.isStepFree == stepFree).toList()..sort((a, b) => a.position.compareTo(b.position));
}

/// Null when any step has no time, so a guess is never shown as a fact.
int? walkMinutes(List<RouteStep> steps) => steps.isEmpty || steps.any((s) => s.minutes == null) ? null : steps.fold<int>(0, (n, s) => n + s.minutes!);
