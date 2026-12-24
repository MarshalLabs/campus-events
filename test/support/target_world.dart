import 'package:campus_events/features/auth/domain/auth.dart';
import 'package:campus_events/features/campus_map/domain/place.dart';
import 'package:campus_events/features/campus_map/domain/route.dart';
import 'package:campus_events/features/events/domain/event.dart';
import 'package:campus_events/features/points/domain/points.dart';
import 'package:campus_events/features/registration/domain/registration.dart';

import 'fakes.dart';

/// The sample people and events of docs/redesign/target, so that a screenshot can
/// lie beside its target picture. The club is the Software Engineering Club.
const _sports = Club(id: 'c3', nameAr: 'نادي الرياضة', nameEn: 'Sports Club', facultyId: 'f2');
const _theatre = Place(id: 'p4', nameAr: 'مدرج الآداب', nameEn: 'Arts auditorium', type: 'hall', lat: 32.04, lng: 35.9, floor: 'الأرضي'), _gym = Place(id: 'p5', nameAr: 'الصالة الرياضية', nameEn: 'Sports hall', type: 'hall', lat: 32.04, lng: 35.9);

final _main = event('git', ar: 'مقدمة في هندسة البرمجيات', en: 'Introduction to software engineering', starts: at(-1), ends: at(5), capacity: 30, registered: 30);

World targetStudent() => World()
  ..inbox = []
  ..unread = {}
  ..events = [
    _main,
    event('poem', ar: 'أمسية شعرية', en: 'Poetry evening', type: EventType.cultural, by: artClub, place: _theatre, starts: at(5, 30), ends: at(7, 30), capacity: 60, registered: 42, excuses: true, about: ('يقرأ طلبة من أربع كليات قصائد من تأليفهم، ثم يُفتح المجال لمن يحب أن يشارك.', 'Students from four faculties read their own poems, then anyone may join in.')),
    event('tennis', ar: 'بطولة كرة الطاولة', en: 'Table tennis cup', type: EventType.sports, by: _sports, place: _gym, starts: at(7), ends: at(9)),
  ]
  ..steps = [
    _step(1, 'ابدأ من البوابة الرئيسية', 'ادخل واجعل غرفة الحرس على يمينك', StepPicture.gate, 1), _step(2, 'امشِ في الممر المشجّر', 'حتى نهايته، نحو دقيقتين', StepPicture.path, 2, landmark: 'سترى مبنى أبيض بنوافذ مقوّسة'),
    _step(3, 'ادخل المكتبة', 'من الباب الزجاجي الكبير أمامك', StepPicture.building, 1), _step(4, 'اصعد إلى الطابق 2', 'الدرج أمامك، والمصعد على يسارك', StepPicture.stairs, 1), _step(5, 'قاعة 201', 'ثالث باب على يمينك', StepPicture.door, 0),
    _step(1, 'المنحدر', '', StepPicture.path, 1, free: true), _step(1, 'من الكلية', '', StepPicture.path, 1, start: StartPoint.faculty), _step(1, 'من الموقف', '', StepPicture.path, 1, start: StartPoint.parking),
  ]
  ..join('git', RegistrationStatus.registered);

RouteStep _step(int n, String title, String text, StepPicture picture, int minutes, {bool free = false, StartPoint start = StartPoint.gate, String? landmark}) =>
    RouteStep(start: start, isStepFree: free, position: n, titleAr: title, titleEn: title, textAr: text, textEn: text, landmarkAr: landmark, landmarkEn: landmark, picture: picture, minutes: minutes, isVerified: true);

World targetAttended() {
  final w = targetStudent()..mine = {};
  final done = [
    ('مقدمة البرمجيات', EventType.workshop, false), ('معرض التخرج', EventType.exhibition, false), ('زراعة الأشجار', EventType.volunteering, true), ('مسابقة البرمجة', EventType.competition, true), ('الذكاء الاصطناعي', EventType.lecture, true),
  ];
  for (final (i, (name, type, sent)) in done.indexed) {
    final e = event('d$i', ar: name, en: name, type: type, starts: at(-24 * (i + 2)));
    w.events = [...w.events, e];
    w.join(e.id, RegistrationStatus.registered, attended: true);
    w.activities.add(Activity(attendanceId: 'a$i', event: e, checkedInAt: e.startsAt, points: 5, isReversed: false, submission: sent ? SubmissionStatus.submitted : SubmissionStatus.notSubmitted));
  }
  return w;
}

const targetPresident = Profile(id: 'u2', studentNumber: '900000021', fullName: 'أحمد تجريبي', facultyId: 'f1', clubs: [ClubRole(clubId: 'c1', role: 'president')]);

World targetClub() => World(me: targetPresident)
  ..inbox = []
  ..count = 12
  ..events = [
    _main,
    event('bugs', ar: 'اكتشاف الثغرات', en: 'Finding bugs', type: EventType.competition, starts: at(100), status: EventStatus.rejected, rejection: 'موعدها يتعارض مع الامتحانات', points: null),
    event('lab', ar: 'زيارة مختبر الشبكات', en: 'Networks lab visit', type: EventType.exhibition, starts: at(120), status: EventStatus.pending, created: at(-49), points: null),
    event('linux', ar: 'أساسيات لينكس', en: 'Linux basics', starts: at(140), status: EventStatus.draft, place: null, points: null),
  ];

World targetAdmin() => World(me: facultyAdmin)
  ..inbox = []
  ..external = []
  ..events = [
    event('cv', ar: 'ورشة كتابة السيرة الذاتية', en: 'CV writing workshop', starts: at(24, 30), ends: at(26, 30), capacity: 40, status: EventStatus.pending, created: at(-73), points: null),
    event('clash', ar: 'لقاء الخريجين', en: 'Alumni meeting', starts: at(23), ends: at(25), points: 5),
    for (var i = 1; i < 4; i++) event('w$i', starts: at(50 + i * 24), status: EventStatus.pending, created: at(-20), points: null),
  ];
