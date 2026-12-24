import 'dart:async';
import 'dart:typed_data';

import 'package:campus_events/core/error/failure.dart';
import 'package:campus_events/features/absence/domain/absence.dart';
import 'package:campus_events/features/admin/domain/admin.dart';
import 'package:campus_events/features/auth/domain/auth.dart';
import 'package:campus_events/features/campus_map/domain/place.dart';
import 'package:campus_events/features/campus_map/domain/route.dart';
import 'package:campus_events/features/channels/domain/channel.dart';
import 'package:campus_events/features/check_in/domain/check_in.dart';
import 'package:campus_events/features/events/domain/event.dart';
import 'package:campus_events/features/external_events/domain/external_event.dart';
import 'package:campus_events/features/notifications/domain/notifications.dart';
import 'package:campus_events/features/organizer/domain/organizer.dart';
import 'package:campus_events/features/organizer/presentation/providers.dart';
import 'package:campus_events/features/points/domain/points.dart';
import 'package:campus_events/features/registration/domain/registration.dart';

/// Thursday 24 December 2026, 10:30 in Amman.
final now = DateTime.utc(2026, 12, 24, 7, 30);
DateTime at(int hours, [int minutes = 0]) => now.add(Duration(hours: hours, minutes: minutes));

const itFaculty = Faculty(id: 'f1', nameAr: 'كلية تكنولوجيا المعلومات', nameEn: 'Faculty of Information Technology');
const artsFaculty = Faculty(id: 'f2', nameAr: 'كلية الفنون والتصميم', nameEn: 'Faculty of Art and Design');
const club = Club(id: 'c1', nameAr: 'نادي هندسة البرمجيات', nameEn: 'Software Engineering Club', facultyId: 'f1', contact: 'club@example.com');
const artClub = Club(id: 'c2', nameAr: 'نادي الفنون', nameEn: 'Art Club', facultyId: 'f2');
const library = Place(id: 'p1', nameAr: 'المكتبة', nameEn: 'Library', type: 'building', lat: 32.0391, lng: 35.9012);
const hall = Place(id: 'p2', nameAr: 'قاعة 201', nameEn: 'Hall 201', type: 'hall', lat: 32.0391, lng: 35.9012, parent: library, floor: '2',
    directionsAr: 'ادخل من الباب الرئيسي.\nاصعد إلى الطابق الثاني.\nالقاعة على اليسار.', directionsEn: 'Enter by the main door.\nGo up to the second floor.\nThe hall is on the left.');

Event event(String id, {String ar = 'ورشة أساسيات Git', String en = 'Git basics workshop', EventType type = EventType.workshop, DateTime? created, DateTime? starts, DateTime? ends, Club by = club, int? capacity, int registered = 0, int? points = 5,
    EventStatus status = EventStatus.published, bool walkIns = false, bool excuses = false, String? form, Booth? booth, Place? place = hall, String? rejection, (String, String)? about}) {
  final s = starts ?? at(3);
  return Event(id: id, club: by, faculty: by == club ? itFaculty : artsFaculty, titleAr: ar, titleEn: en, type: type, createdAt: created, status: status, startsAt: s, endsAt: ends ?? s.add(const Duration(hours: 2)),
      checkInOpensAt: s.subtract(const Duration(minutes: 15)), checkInClosesAt: (ends ?? s.add(const Duration(hours: 2))).add(const Duration(minutes: 15)), place: place, booth: booth, capacity: capacity, registeredCount: registered,
      points: points, allowsWalkIns: walkIns, excusesAbsence: excuses, registrationUrl: form, rejectionReason: rejection,
      descriptionAr: about?.$1 ?? 'ورشة عملية للمبتدئين عن حفظ نسخ المشروع والعمل عليه مع الفريق.', descriptionEn: about?.$2 ?? 'A hands-on workshop for beginners about saving versions of a project and working on it as a team.');
}

ExternalEvent outside(String id, {DateTime? deadline, double fee = 0, bool online = false, ExternalStatus status = ExternalStatus.published, String? clubId}) => ExternalEvent(id: id, titleAr: 'هاكاثون المدن الذكية', titleEn: 'Smart cities hackathon',
    descriptionAr: 'مسابقة لمدة يومين لفرق الطلبة.', descriptionEn: 'A two-day contest for student teams.', type: ExternalType.hackathon, field: ExternalField.technology, organizer: 'Example Foundation', startsAt: at(240), endsAt: at(264),
    deadline: deadline ?? at(60), officialUrl: 'https://hackathon.example.org/apply', status: status, isOnline: online, city: 'عمّان', place: 'مركز المعارض', fee: fee, eligibility: 'طلبة الجامعات', teamSize: '3 - 5', clubId: clubId);

RouteStep routeStep(int n, String en, String ar, {StartPoint start = StartPoint.gate, bool stepFree = false, StepPicture picture = StepPicture.path, int? minutes}) =>
    RouteStep(start: start, isStepFree: stepFree, position: n, titleAr: ar, titleEn: en, picture: picture, minutes: minutes);

const student = Profile(id: 'u1', studentNumber: '900000001', fullName: 'سارة طالبة تجريبية', facultyId: 'f1', interests: ['workshop']);
const president = Profile(id: 'u2', studentNumber: '900000021', fullName: 'رئيس تجريبي', facultyId: 'f1', clubs: [ClubRole(clubId: 'c1', role: 'president')]);
const facultyAdmin = Profile(id: 'u3', fullName: 'مسؤول تجريبي', adminFacultyIds: ['f1']);
const superAdmin = Profile(id: 'u4', fullName: 'مسؤول عام تجريبي', isSuperAdmin: true);

/// The whole server in memory. Each test gets its own.
class World {
  World({this.me = student, bool signedIn = true}) : _uid = signedIn ? me.id : null;
  Profile me;
  String? _uid;
  final _user = StreamController<String?>.broadcast();
  void setUser(String? id) {
    _uid = id;
    _user.add(id);
  }

  /// When set, every read fails with it.
  Failure? broken;
  final calls = <String>[];
  T ok<T>(T value) => broken != null ? throw broken! : value;

  List<Event> events = [
    event('now', ar: 'معرض مشاريع التخرج', en: 'Graduation projects fair', starts: at(-1), ends: at(3), walkIns: true, booth: const Booth(name: 'ركن 4', lat: 32.0388, lng: 35.9016)),
    event('today', capacity: 30, registered: 12, excuses: true),
    event('full', ar: 'ورشة التصوير', en: 'Photography workshop', starts: at(50), by: artClub, capacity: 20, registered: 20, points: 3),
    event('form', ar: 'يوم التطوع', en: 'Volunteering day', starts: at(74), form: 'https://docs.google.com/forms/d/e/example', points: 10),
  ];
  List<ExternalEvent> external = [outside('x1'), outside('x2', deadline: at(-5), fee: 12.5, online: true)];
  List<ExternalEvent> saved = [];
  Map<String, MyEvent> mine = {};
  List<Activity> activities = [];
  List<AbsenceForm> forms = [];
  List<ChannelPost> posts = [
    ChannelPost(id: 'm1', eventId: 'today', kind: PostKind.alert, body: 'تغيّر المكان: قاعة 201\nPlace changed: Hall 201', systemKind: 'place_changed', createdAt: at(-2), isPinned: true),
    ChannelPost(id: 'm2', eventId: 'today', kind: PostKind.message, body: 'أحضروا الحاسوب المحمول.', createdAt: at(-3), linkUrl: 'https://example.com/a', attachment: 'today/171_plan.pdf', isEdited: true),
  ];
  List<AppNotification> inbox = [
    AppNotification(id: 'n1', type: 'channel_alert', title: 'تغيّر المكان', body: 'ورشة أساسيات Git: قاعة 201', targetType: 'channel', targetId: 'today', createdAt: at(-2), isRead: false),
    AppNotification(id: 'n2', type: 'reminder', title: 'تذكير', body: 'تبدأ الفعالية غداً', targetType: 'event', targetId: 'today', createdAt: at(-20), isRead: true),
  ];
  List<Attendee> roster = [
    Attendee(userId: 'a', name: 'طالب تجريبي أول', studentNumber: '900000002', status: 'registered', attendanceId: 'at1', checkedInAt: at(0)),
    Attendee(userId: 'b', name: 'طالب تجريبي ثانٍ', studentNumber: '900000003', status: 'registered', attendanceId: 'at2', checkedInAt: at(0, 5), isManual: true, reason: 'الكاميرا لا تعمل'),
    const Attendee(userId: 'c', name: 'طالب تجريبي ثالث', studentNumber: '900000004', status: 'waitlisted'),
  ];
  List<RouteStep> steps = [
    routeStep(1, 'Enter by the main gate', 'ادخل من البوابة الرئيسية', picture: StepPicture.gate, minutes: 1), routeStep(2, 'Go up the stairs', 'اصعد الدرج', picture: StepPicture.stairs, minutes: 2),
    routeStep(3, 'The hall is on the left', 'القاعة على اليسار', picture: StepPicture.door, minutes: 1),
    routeStep(1, 'Take the ramp', 'استخدم المنحدر', stepFree: true, minutes: 3), routeStep(1, 'Leave the parking', 'اخرج من الموقف', start: StartPoint.parking),
  ];
  Map<String, int> unread = {'today': 2};
  Failure? scanError;
  bool pushAllowed = true, stopFails = false, submitFails = false;
  int count = 7;
  bool hallHasRoute = true;

  /// Holds the answer to a scan until it completes.
  Completer<void>? scanGate;
  void join(String id, RegistrationStatus s, {bool attended = false}) => mine[id] = MyEvent(event: events.firstWhere((e) => e.id == id), status: s, attended: attended);
  void attend(String id) {
    join(id, RegistrationStatus.registered, attended: true);
    activities.add(Activity(attendanceId: 'act-$id', event: events.firstWhere((e) => e.id == id), checkedInAt: now, points: 5, isReversed: false, submission: SubmissionStatus.notSubmitted));
  }
}

class FakeAuth implements AuthRepository {
  FakeAuth(this.w);
  final World w;
  @override
  Stream<String?> watchUserId() async* {
    yield w._uid;
    yield* w._user.stream;
  }

  @override
  String? get userId => w._uid;
  @override
  Future<void> sendCode(String email) async {
    w.ok(null);
    w.calls.add('code $email');
  }
  @override
  Future<void> verifyCode(String email, String code) async {
    if (code != '123456') throw const Failure(FailureKind.codeWrong);
    w.setUser(w.me.id);
  }

  @override
  Future<Profile> profile() async => w.me; // Works even when [World.broken] is set, so that screens can open
  @override
  Future<List<Faculty>> faculties() async => w.ok(const [itFaculty, artsFaculty]);
  @override
  Future<void> saveProfile({String? fullName, String? facultyId, String? locale, List<String>? interests}) async =>
      w.me = Profile(id: w.me.id, studentNumber: w.me.studentNumber, fullName: fullName ?? w.me.fullName, facultyId: facultyId ?? w.me.facultyId, interests: interests ?? w.me.interests, clubs: w.me.clubs, isSuperAdmin: w.me.isSuperAdmin, adminFacultyIds: w.me.adminFacultyIds);
  @override
  Future<void> signOut() async => w.setUser(null);
  @override
  Future<void> deleteAccount() async {
    w.calls.add('delete account');
    w.setUser(null);
  }
}

class FakeEvents implements EventsRepository {
  FakeEvents(this.w);
  final World w;
  @override
  Future<List<Event>> upcoming() async => w.ok(w.events);
  @override
  Future<List<Event>> search(EventFilter f) async => w.ok(w.events.where((e) => '${e.titleAr} ${e.titleEn}'.toLowerCase().contains(f.query.toLowerCase()) && (f.type == null || e.type == f.type)).toList());
  @override
  Future<Event> byId(String id) async => w.ok(w.events.firstWhere((e) => e.id == id));
  @override
  Future<List<Club>> clubs() async => w.ok(const [club, artClub]);
}

class FakeRegistrations implements RegistrationRepository {
  FakeRegistrations(this.w);
  final World w;
  @override
  Future<List<MyEvent>> mine() async => w.ok(w.mine.values.toList());
  @override
  Future<RegistrationStatus> register(String id, {bool external = false}) async {
    final e = w.events.firstWhere((e) => e.id == id);
    final s = e.isFull ? RegistrationStatus.waitlisted : RegistrationStatus.registered;
    w.ok(null);
    w.calls.add('register $id${external ? ' external' : ''}');
    w.join(id, s);
    return s;
  }

  @override
  Future<void> cancel(String id) async {
    w.calls.add('cancel $id');
    w.mine.remove(id);
  }
}

class FakeExternal implements ExternalEventsRepository {
  FakeExternal(this.w);
  final World w;
  ExternalDraft? draft;
  @override
  Future<List<ExternalEvent>> search(ExternalFilter f) async => w.ok(w.external.where((e) => e.status == ExternalStatus.published && '${e.titleAr} ${e.titleEn}'.contains(f.query) && (f.free == null || e.isFree) && (f.online == null || e.isOnline == f.online)).toList());
  @override
  Future<ExternalEvent> byId(String id) async => w.ok(w.external.firstWhere((e) => e.id == id));
  @override
  Future<List<ExternalEvent>> saved() async => w.ok(w.saved.toList());
  @override
  Future<void> setSaved(String id, bool s) async => s ? w.saved.add(w.external.firstWhere((e) => e.id == id)) : w.saved.removeWhere((e) => e.id == id);
  @override
  Future<void> report(String id, String reason) async => w.calls.add('report $id $reason');
  @override
  Future<void> save(ExternalDraft d, {String? id}) async => w.calls.add('external ${d.titleEn} club=${d.clubId}');
  @override
  Future<List<ExternalEvent>> waiting() async => w.ok(w.external.where((e) => e.status == ExternalStatus.pending).toList());
  @override
  Future<List<ExternalReport>> openReports() async => w.ok([if (w.external.any((e) => e.id == 'x1')) const ExternalReport(eventId: 'x1', title: 'هاكاثون المدن الذكية', reason: 'الرابط لا يعمل')]);
  @override
  Future<void> review(String id, {required bool approve, String? reason}) async => w.calls.add('review $id $approve $reason');
  @override
  Future<void> remove(String id) async => w.calls.add('remove $id');
  @override
  Future<void> resolveReports(String id) async => w.calls.add('resolve $id');
}

class FakePlaces implements PlacesRepository, MapsLauncher {
  FakePlaces(this.w);
  final World w;
  bool hasMaps = true;
  @override
  Future<List<Place>> places() async => w.ok(const [library, hall]);
  @override
  Future<WalkRoutes> routes(String placeId) async => w.ok(WalkRoutes(placeId == hall.id && w.hallHasRoute || placeId == library.id ? w.steps : const []));
  @override
  Future<bool> walkTo(double lat, double lng) async {
    w.calls.add('walk $lat,$lng');
    return hasMaps;
  }
}

class FakeChannel implements ChannelRepository {
  FakeChannel(this.w);
  final World w;
  @override
  Stream<List<ChannelPost>> watch(String id) => w.broken != null ? Stream.error(w.broken!) : Stream.value(w.posts);
  @override
  Future<void> post(String id, NewPost p) async => w.calls.add('post ${p.kind.name} ${p.body} ${p.fileName ?? ''}'.trim());
  @override
  Future<void> edit(String id, {String? body, bool? pinned}) async => w.calls.add('edit $id $body $pinned');
  @override
  Future<void> delete(String id) async => w.calls.add('delete $id');
  @override
  Future<bool> isMuted(String id) async => false;
  @override
  Future<void> setMuted(String id, bool m) async => w.calls.add('mute $m');
  @override
  Future<void> markRead(String id) async => w.unread = {...w.unread}..remove(id);
  @override
  Future<Map<String, int>> unread() async => w.ok(w.unread);
  @override
  Future<Uri> attachmentLink(String path) async => Uri.parse('https://example.com/$path');
}

class FakeCheckIn implements CheckInRepository {
  FakeCheckIn(this.w);
  final World w;
  int tokens = 0;
  @override
  Future<CheckInResult> scan(String token, {double? lat, double? lng}) async {
    await w.scanGate?.future;
    if (w.scanError != null && lat == null) throw w.scanError!;
    w.calls.add('scan $token ${lat ?? ''}'.trim());
    final e = w.events.first;
    w.attend(e.id);
    return CheckInResult(eventId: e.id, titleAr: e.titleAr, titleEn: e.titleEn, points: 5);
  }

  @override
  Future<CheckInToken> token(String id) async => w.ok(CheckInToken('token-${++tokens}', DateTime.now().add(const Duration(seconds: 45))));
  @override
  Future<void> manual(String id, String n, String r) async => w.calls.add('manual $n $r');
  @override
  Stream<int> watchCount(String id) => Stream.value(w.count);
}

class FakePoints implements PointsRepository, PointsSubmitter {
  FakePoints(this.w);
  final World w;
  @override
  Future<List<Activity>> activities() async => w.ok(w.activities.toList());
  void _set(String id, SubmissionStatus s) => w.activities = [
        for (final a in w.activities) a.attendanceId != id ? a : Activity(attendanceId: id, event: a.event, checkedInAt: a.checkedInAt, points: a.points, isReversed: a.isReversed, submission: s),
      ];
  @override
  Future<void> submit(String id) async => _set(id, SubmissionStatus.submitted);
  @override
  Future<void> undo(String id) async => _set(id, SubmissionStatus.notSubmitted);
}

class FakeAbsence implements AbsenceRepository {
  FakeAbsence(this.w);
  final World w;
  @override
  Future<List<AbsenceForm>> forEvent(String id) async => w.ok(w.forms.toList());
  @override
  Future<void> save(String id, AbsenceForm f) async => w.forms.add(AbsenceForm(id: 'form${w.forms.length}', courseName: f.courseName, courseNumber: f.courseNumber, doctorName: f.doctorName));
  @override
  Future<void> setSubmitted(String id, bool s) async => w.calls.add('absence submitted $s');
  @override
  Future<void> delete(String id) async => w.forms.removeWhere((f) => f.id == id);
}

class FakeNotifications implements NotificationsRepository, PushGateway {
  FakeNotifications(this.w);
  final World w;
  @override
  Stream<List<AppNotification>> watch() => w.broken != null ? Stream.error(w.broken!) : Stream.value(w.inbox);
  @override
  Stream<AppNotification> arrivals() => const Stream.empty();
  @override
  Future<void> markRead(String id) async => w.calls.add('read $id');
  @override
  Future<void> markAllRead() async => w.calls.add('read all');
  @override
  Future<NotificationSettings> settings() async => w.ok(const NotificationSettings());
  @override
  Future<void> saveSettings(NotificationSettings s) async => w.calls.add('settings ${s.reminders} ${s.channelMessages}');
  @override
  Future<bool> askPermission() async {
    w.calls.add('ask permission');
    return w.pushAllowed;
  }

  @override
  Future<void> start({required void Function(String route) onOpen}) async {}
  @override
  Future<void> stop() async => w.stopFails ? throw StateError('push') : w.calls.add('push stop');
}

class FakeOrganizer implements OrganizerRepository, FileOutput {
  FakeOrganizer(this.w);
  final World w;
  EventDraft? draft;
  String? csv;
  @override
  Future<List<Event>> clubEvents(String id) async => w.ok(w.events.where((e) => e.club.id == id).toList());
  @override
  Future<String> saveEvent(EventDraft d, {String? id}) async {
    draft = d;
    w.calls.add('save ${id ?? 'new'}');
    if (id == null) w.events = [...w.events, event('new', ar: d.titleAr, en: d.titleEn, starts: d.startsAt, ends: d.endsAt, status: EventStatus.draft, points: null)];
    return id ?? 'new';
  }

  @override
  Future<void> submit(String id) async => w.submitFails ? throw const Failure(FailureKind.unknown) : w.calls.add('submit $id');
  @override
  Future<void> cancel(String id) async => w.calls.add('cancel event $id');
  @override
  Future<List<Attendee>> roster(String id) async => w.ok(w.roster);
  @override
  Future<void> saveClub(String id, {String? description, String? contact, String? logoUrl}) async => w.calls.add('club $description');
  @override
  Future<String> uploadImage(String id, Uint8List b, String m, {String name = 'logo'}) async => 'https://example.com/$name.png';
  @override
  Future<void> shareCsv(String name, String content) async => csv = content;
  @override
  Future<void> printPdf(String name, Uint8List bytes) async => w.calls.add('pdf $name ${bytes.length > 1000}');
}

class FakeAdmin implements AdminRepository {
  FakeAdmin(this.w);
  final World w;
  void _c(String s) => w.calls.add(s);
  @override
  Future<List<Event>> waiting() async => w.ok(w.events.where((e) => e.status == EventStatus.pending).toList());
  @override
  Future<void> approve(String id, {required int points, required bool excusesAbsence}) async => _c('approve $id $points $excusesAbsence');
  @override
  Future<void> reject(String id, String reason) async => _c('reject $id $reason');
  @override
  Future<void> setPoints(String id, {required int points, required bool excusesAbsence}) async => _c('points $id $points');
  @override
  Future<void> reversePoints(String id, String reason) async => _c('reverse $id $reason');
  @override
  Future<void> saveClub({String? id, required String nameAr, required String nameEn, String? facultyId, bool isActive = true}) async => _c('save club $nameEn $facultyId');
  @override
  Future<List<Leader>> leaders(String id) async => w.ok(const [Leader(role: 'president', name: 'رئيس تجريبي', studentNumber: '900000021')]);
  @override
  Future<void> setLeader(String c, String role, String n) async => _c('leader $c $role $n');
  @override
  Future<void> removeLeader(String c, String role) async => _c('remove leader $role');
  @override
  Future<void> saveFaculty({String? id, required String nameAr, required String nameEn}) async => _c('faculty $nameEn');
  @override
  Future<void> deleteFaculty(String id) async => _c('delete faculty $id');
  @override
  Future<List<FacultyAdmin>> admins() async => w.ok(const [FacultyAdmin(roleId: 'r1', facultyId: 'f1', email: 'it.admin@staff.example', name: 'مسؤول تجريبي')]);
  @override
  Future<void> addAdmin(String login, Faculty f) async => _c('add admin $login ${f.id}');
  @override
  Future<void> removeAdmin(String id) async => _c('remove admin $id');
  @override
  Future<List<String>> staff() async => w.ok(const ['it.admin@staff.example', 'super.admin@staff.example']);
  @override
  Future<void> addStaff(String email) async => _c('add staff $email');
  @override
  Future<void> removeStaff(String email) async => _c('remove staff $email');
}
