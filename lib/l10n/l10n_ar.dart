// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class L10nAr extends L10n {
  L10nAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Campus Events';

  @override
  String get about => 'عن التطبيق';

  @override
  String get aboutBody =>
      'يجمع التطبيق فعاليات الجامعة في مكان واحد: التسجيل، والوصول إلى المكان، وتسجيل الحضور، وحفظ بيانات النشاط لتعبئة النموذج الورقي.';

  @override
  String get aboutClub => 'نبذة عن النادي';

  @override
  String get aboutEvent => 'التفاصيل';

  @override
  String get absenceDetails => 'بيانات نموذج الغياب';

  @override
  String get absenceExcused => 'تشمل عذر غياب';

  @override
  String get absenceExcusedHelp => 'تتيح للطلبة تجهيز بيانات نموذج الغياب.';

  @override
  String get absenceNotAvailable => 'لا تشمل هذه الفعالية عذر غياب';

  @override
  String get absenceNote =>
      'هذه البيانات لمساعدتك في تعبئة النموذج الورقي. لا يُحتسب الغياب بعذر إلا بعد أن تقبل الجامعة النموذج الموقّع.';

  @override
  String get absenceStep1 => 'انسخ البيانات إلى نموذج الغياب الورقي.';

  @override
  String get absenceStep2 => 'اطلب توقيع مدرّس المادة قبل موعد الفعالية.';

  @override
  String get absenceStep3 =>
      'سلّم النموذج الموقّع إلى السكرتيرة قبل موعد الفعالية.';

  @override
  String get activeClub => 'النادي فعّال';

  @override
  String get activeClubHelp => 'لا يستطيع النادي غير الفعّال إضافة فعاليات.';

  @override
  String get add => 'إضافة';

  @override
  String get addAdmin => 'إضافة مسؤول';

  @override
  String addAdminFor(String name) {
    return 'إضافة مسؤول: $name';
  }

  @override
  String get addAdminHelp =>
      'يجب أن يكون الشخص قد دخل إلى التطبيق مرة واحدة على الأقل.';

  @override
  String get addClub => 'إضافة نادٍ';

  @override
  String get addFaculty => 'إضافة كلية';

  @override
  String get addLecture => 'إضافة محاضرة';

  @override
  String get addOutside => 'إضافة فعالية خارج الجامعة';

  @override
  String get addStaff => 'إضافة موظف';

  @override
  String get addStaffHelp => 'يستطيع صاحب هذا البريد الدخول إلى التطبيق.';

  @override
  String adminCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مسؤول',
      many: '$n مسؤولاً',
      few: '$n مسؤولين',
      two: 'مسؤولان',
      one: 'مسؤول واحد',
      zero: 'لا يوجد مسؤول',
    );
    return '$_temp0';
  }

  @override
  String get alert => 'تنبيه';

  @override
  String get alertHelp =>
      'لتغيير مهم مثل القاعة أو الإلغاء. يصل إلى الجميع حتى من أوقف رسائل القناة.';

  @override
  String get all => 'الكل';

  @override
  String get allowNotifications => 'تفعيل الإشعارات';

  @override
  String get alreadyIn => 'حضورك مسجّل';

  @override
  String get alwaysInInbox =>
      'تصل تغييرات الوقت والمكان والإلغاء إلى صندوق الإشعارات دائماً.';

  @override
  String get anyDate => 'أي تاريخ';

  @override
  String get approvals => 'طلبات الموافقة';

  @override
  String get approve => 'موافقة';

  @override
  String get approveAndPublish => 'موافقة ونشر';

  @override
  String get approveEvent => 'الموافقة على الفعالية';

  @override
  String get approveOutsideTitle => 'نشر هذه الفعالية؟';

  @override
  String get askOrganizer => 'يستطيع المنظّم تسجيل حضورك يدوياً.';

  @override
  String get assign => 'تعيين';

  @override
  String get assignHelp =>
      'يجب أن يكون الطالب قد دخل إلى التطبيق مرة واحدة على الأقل.';

  @override
  String assignRole(String role) {
    return 'تعيين $role';
  }

  @override
  String get attachFile => 'إرفاق ملف أو صورة';

  @override
  String get attended => 'تم الحضور';

  @override
  String get attendedAction => 'تم الحضور. عرض سجل الأنشطة';

  @override
  String attendedOf(int came, int total) {
    return 'حضر $came من $total';
  }

  @override
  String get back => 'رجوع';

  @override
  String get boothName => 'اسم الركن';

  @override
  String get boothPin => 'موقع الركن';

  @override
  String get browseEvents => 'تصفّح الفعاليات';

  @override
  String byOrganizer(String name) {
    return 'تنظيم: $name';
  }

  @override
  String get cameraDenied =>
      'يحتاج مسح الرمز إلى الكاميرا. يمكن السماح بها من الإعدادات، أو طلب التسجيل اليدوي من المنظّم.';

  @override
  String get cameraFailed => 'تعذّر تشغيل الكاميرا';

  @override
  String get campusMap => 'خريطة الجامعة';

  @override
  String get cancelEvent => 'إلغاء الفعالية';

  @override
  String cancelEventBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'سيصل إشعار إلى $n طالب مسجّل.',
      many: 'سيصل إشعار إلى $n طالباً مسجّلاً.',
      few: 'سيصل إشعار إلى $n طلاب مسجّلين.',
      two: 'سيصل إشعار إلى طالبين مسجّلين.',
      one: 'سيصل إشعار إلى طالب واحد مسجّل.',
      zero: 'لم يسجّل أحد بعد.',
    );
    return '$_temp0 لا يمكن التراجع عن الإلغاء.';
  }

  @override
  String get cancelEventTitle => 'إلغاء هذه الفعالية؟';

  @override
  String get cancelRegistration => 'إلغاء التسجيل';

  @override
  String get cancelRegistrationBody =>
      'سيذهب المقعد إلى أول اسم في قائمة الانتظار، ولن تظهر لك قناة الفعالية.';

  @override
  String get cancelRegistrationTitle => 'إلغاء التسجيل؟';

  @override
  String get changeLogo => 'تغيير الشعار';

  @override
  String get changePoints => 'تعديل النقاط';

  @override
  String get changesLive => 'حُفظت التغييرات وظهرت للطلبة';

  @override
  String get channel => 'قناة الفعالية';

  @override
  String get channelMessages => 'رسائل القنوات';

  @override
  String get channelMessagesHelp => 'الرسائل العادية من منظّمي فعالياتك.';

  @override
  String get checkDistance => 'التحقق من القرب من المكان';

  @override
  String get checkDistanceHelp =>
      'يُطلب موقع الهاتف مرة واحدة عند تسجيل الحضور، ولا يُحفظ.';

  @override
  String get checkedIn => 'سُجّل حضورك';

  @override
  String checkedInCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'حضر $n طالب',
      many: 'حضر $n طالباً',
      few: 'حضر $n طلاب',
      two: 'حضر طالبان',
      one: 'حضر طالب واحد',
      zero: 'لا يوجد حضور بعد',
    );
    return '$_temp0';
  }

  @override
  String get checkForm => 'بعض الحقول تحتاج إلى مراجعة';

  @override
  String get checkIn => 'سجّل حضورك';

  @override
  String get checkInFailed => 'لم يُسجَّل الحضور';

  @override
  String checkInHours(String range) {
    return 'تسجيل الحضور: $range';
  }

  @override
  String get checkInStudent => 'تسجيل حضور الطالب';

  @override
  String get checkInTime => 'وقت الحضور';

  @override
  String get checkOrganizer =>
      'قبل النشر، تأكّد أن الجهة المنظّمة حقيقية وأن الرابط هو الرابط الرسمي.';

  @override
  String get city => 'المدينة';

  @override
  String get clearFilters => 'مسح التصفية';

  @override
  String get club => 'النادي';

  @override
  String get clubEvents => 'فعاليات الأندية';

  @override
  String get clubs => 'الأندية';

  @override
  String codeGoesTo(String email) {
    return 'سيصل الرمز إلى $email';
  }

  @override
  String get codeHelp =>
      'لم يصل الرمز؟ قد يكون في البريد غير المرغوب فيه. تنتهي صلاحية الرمز بعد 10 دقائق.';

  @override
  String get codeInvalid => 'الرمز مكوّن من 6 أرقام';

  @override
  String get codeLabel => 'رمز الدخول';

  @override
  String get codeSentAgain => 'أُرسل رمز جديد';

  @override
  String codeSentTo(String email) {
    return 'أُرسل رمز من 6 أرقام إلى $email';
  }

  @override
  String get codeTitle => 'رمز الدخول';

  @override
  String get contact => 'وسيلة التواصل';

  @override
  String get contactClub => 'نسخ وسيلة التواصل مع النادي';

  @override
  String get contactHelp =>
      'بريد أو حساب النادي. يظهر للطلبة، فلا تكتب رقماً شخصياً.';

  @override
  String get continueAction => 'متابعة';

  @override
  String get copied => 'تم النسخ';

  @override
  String get copyAll => 'نسخ الكل';

  @override
  String copyField(String field) {
    return 'نسخ $field';
  }

  @override
  String get copyLocation => 'نسخ الموقع';

  @override
  String get copyToForm => 'انقل هذه البيانات إلى النموذج الورقي';

  @override
  String get courseName => 'اسم المادة';

  @override
  String get courseNumber => 'رقم المادة';

  @override
  String get createEvent => 'إنشاء فعالية';

  @override
  String daysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'باقي $n يوم للتسجيل',
      many: 'باقي $n يوماً للتسجيل',
      few: 'باقي $n أيام للتسجيل',
      two: 'باقي يومان للتسجيل',
      one: 'باقي يوم واحد للتسجيل',
      zero: 'ينتهي التسجيل اليوم',
    );
    return '$_temp0';
  }

  @override
  String get deadline => 'آخر موعد للتسجيل';

  @override
  String get deadlineBeforeEnd =>
      'يجب أن يكون آخر موعد للتسجيل قبل نهاية الفعالية';

  @override
  String get delete => 'حذف';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountBody =>
      'سيُحذف حسابك وتسجيلاتك وسجل أنشطتك نهائياً. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteAccountTitle => 'حذف الحساب؟';

  @override
  String get deleteFacultyBody => 'لا يمكن حذف كلية مرتبطة بأندية أو فعاليات.';

  @override
  String get deleteFacultyTitle => 'حذف هذه الكلية؟';

  @override
  String get deleteLectureTitle => 'حذف بيانات هذه المحاضرة؟';

  @override
  String get deletePostTitle => 'حذف هذا المنشور؟';

  @override
  String get deputy => 'نائب الرئيس';

  @override
  String get descriptionAr => 'الوصف بالعربية';

  @override
  String get descriptionEn => 'الوصف بالإنجليزية';

  @override
  String get distanceMeters => 'المسافة المسموحة (متر)';

  @override
  String get distanceRange => 'أدخل رقماً من 30 إلى 2000';

  @override
  String get doctorName => 'اسم الدكتور';

  @override
  String get done => 'تم';

  @override
  String get draftSaved => 'حُفظت المسودة';

  @override
  String get dropPin => 'تحديد موقع الركن';

  @override
  String get dropPinHelp => 'اضغط على الخريطة في مكان الركن.';

  @override
  String get edit => 'تعديل';

  @override
  String get editClub => 'تعديل النادي';

  @override
  String get edited => 'معدّل';

  @override
  String get editEvent => 'تعديل الفعالية';

  @override
  String get editListing => 'تعديل الفعالية';

  @override
  String get editPost => 'تعديل المنشور';

  @override
  String get emailInvalid => 'أدخل بريداً صحيحاً، مثل name@example.com';

  @override
  String get endAfterStart => 'يجب أن تكون النهاية بعد البداية';

  @override
  String get ends => 'النهاية';

  @override
  String get errAlreadyAttended => 'حضورك مسجّل، فلا يمكن إلغاء التسجيل.';

  @override
  String get errAlreadyCheckedIn => 'الحضور مسجّل سابقاً، والنقاط محفوظة.';

  @override
  String get errAlreadyReversed => 'سُحبت هذه النقاط سابقاً.';

  @override
  String get errCannotCheckInSelf =>
      'لا يمكنك تسجيل حضورك بنفسك. اطلب ذلك من منظّم آخر.';

  @override
  String get errCannotRemoveSelf => 'لا يمكنك إزالة حسابك من هنا.';

  @override
  String get errCannotReviewOwnEvent =>
      'لا يمكنك الموافقة على فعالية أضفتها. يراجعها مسؤول آخر.';

  @override
  String get errCapacityBelowRegistered =>
      'عدد المسجّلين أكبر من عدد المقاعد الجديد. أدخل رقماً أكبر.';

  @override
  String get errCheckInClosed => 'انتهى وقت تسجيل الحضور لهذه الفعالية.';

  @override
  String get errCheckInNotOpen =>
      'لم يبدأ تسجيل الحضور بعد. اسأل المنظّم عن موعد بدئه.';

  @override
  String get errCodeWrong =>
      'الرمز غير صحيح أو انتهت صلاحيته. راجع الرمز أو اطلب رمزاً جديداً.';

  @override
  String get errDuplicate => 'هذه البيانات موجودة سابقاً.';

  @override
  String get errEmailNotAllowed =>
      'هذا البريد غير مسموح به. يلزم بريد الجامعة، أو بريد أضافته الإدارة للموظفين.';

  @override
  String get errEventEnded => 'انتهت هذه الفعالية.';

  @override
  String get errEventHasAttendance =>
      'سُجّل حضور في هذه الفعالية، فلا يمكن إلغاؤها.';

  @override
  String get errEventInPast => 'وقت الفعالية في الماضي. اختر وقتاً قادماً.';

  @override
  String get errEventIsClosed => 'انتهت الفعالية أو أُلغيت، فلا يمكن تعديلها.';

  @override
  String get errEventNotOpen => 'التسجيل غير متاح لهذه الفعالية.';

  @override
  String get errFacultyRequired => 'يجب اختيار الكلية.';

  @override
  String get errLocationRequired =>
      'تتحقق هذه الفعالية من القرب من المكان. اسمح بالموقع ثم أعد المسح.';

  @override
  String get errNotAllowed => 'لا يملك حسابك صلاحية لذلك.';

  @override
  String get errNotRegistered =>
      'لم تسجّل في هذه الفعالية، ولا تقبل حضوراً بلا تسجيل.';

  @override
  String get errOffline => 'لا يوجد اتصال. تحقّق من الإنترنت ثم حاول مرة أخرى.';

  @override
  String get errOnlySuperAdminMovesClubs =>
      'المسؤول العام وحده ينقل النادي إلى كلية أخرى.';

  @override
  String get errorTitle => 'تعذّر عرض الصفحة';

  @override
  String get errPlaceRequired => 'يجب اختيار مكان أو تحديد موقع ركن.';

  @override
  String get errPointsLocked => 'بدأ تسجيل الحضور، فلا يمكن تعديل النقاط.';

  @override
  String get errPointsRequired =>
      'يجب تحديد النقاط قبل الموافقة. يمكن أن تكون 0.';

  @override
  String get errProfileIncomplete => 'أكمل بياناتك أولاً: الاسم والكلية.';

  @override
  String get errReasonRequired => 'يجب كتابة السبب.';

  @override
  String get errRegistrationTypeLocked =>
      'لا يمكن تغيير طريقة التسجيل بعد النشر.';

  @override
  String get errSignedOut => 'انتهت الجلسة. سجّل الدخول من جديد.';

  @override
  String get errStudentNotFound =>
      'لا يوجد حساب بهذا الرقم الجامعي. يجب أن يدخل الطالب إلى التطبيق أولاً.';

  @override
  String get errStudentsOnly => 'هذه الخطوة للطلبة فقط.';

  @override
  String get errTokenExpired => 'انتهت صلاحية الرمز. امسح الرمز الظاهر الآن.';

  @override
  String get errTokenInvalid =>
      'هذا ليس رمز حضور صالحاً. امسح الرمز الظاهر على شاشة المنظّم.';

  @override
  String get errTooFar => 'موقعك بعيد عن مكان الفعالية. اقترب ثم أعد المسح.';

  @override
  String get errTooManyTries => 'محاولات كثيرة. انتظر دقيقة ثم حاول مرة أخرى.';

  @override
  String get errUnknown => 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get errUserNotFound =>
      'لا يوجد حساب بهذه البيانات. يجب أن يدخل الشخص إلى التطبيق أولاً.';

  @override
  String get errWrongSource =>
      'تستخدم هذه الفعالية طريقة تسجيل أخرى. حدّث الصفحة.';

  @override
  String get errWrongStatus => 'تغيّرت حالة هذا الطلب. حدّث الصفحة.';

  @override
  String get eventCancelled => 'أُلغيت هذه الفعالية';

  @override
  String get eventDetails => 'تفاصيل الفعالية';

  @override
  String get eventEnded => 'انتهت هذه الفعالية';

  @override
  String get eventPublished => 'نُشرت الفعالية';

  @override
  String get eventRejected => 'رُفض الطلب وأُرسل السبب';

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get exportNote =>
      'يحتوي الملف على أسماء وأرقام جامعية. لا تشاركه إلا مع الجهة المسؤولة.';

  @override
  String get faculties => 'الكليات';

  @override
  String get facultiesAndAdmins => 'الكليات والمسؤولون';

  @override
  String get faculty => 'الكلية';

  @override
  String get facultyOnForm => 'الكلية المنظّمة';

  @override
  String get facultyRequired => 'اختر الكلية';

  @override
  String get fee => 'رسوم المشاركة';

  @override
  String get feeHelp => 'بالدينار الأردني. اتركه فارغاً إذا كانت مجانية.';

  @override
  String feeJod(String amount) {
    return '$amount دينار';
  }

  @override
  String get field => 'المجال';

  @override
  String get fieldBusiness => 'الأعمال';

  @override
  String get fieldDesign => 'التصميم';

  @override
  String get fieldEngineering => 'الهندسة';

  @override
  String get fieldHealth => 'الصحة';

  @override
  String get fieldHumanities => 'العلوم الإنسانية';

  @override
  String get fieldLaw => 'القانون';

  @override
  String get fieldScience => 'العلوم';

  @override
  String get fieldTechnology => 'التكنولوجيا';

  @override
  String get fileTooBig => 'حجم الملف أكبر من 10 ميغابايت. اختر ملفاً أصغر.';

  @override
  String get fileTypes => 'يمكن إرفاق PDF أو صورة فقط (JPG أو PNG أو WebP).';

  @override
  String get filters => 'تصفية';

  @override
  String floor(String floor) {
    return 'الطابق $floor';
  }

  @override
  String get formActivity => 'اسم النشاط';

  @override
  String get formClub => 'النادي';

  @override
  String get formDate => 'التاريخ';

  @override
  String get formFaculty => 'الكلية المنظّمة';

  @override
  String get formFinishedBody =>
      'إذا أرسلت نموذج النادي، تظهر الفعالية في قائمة فعالياتك وتصلك تذكيراتها.';

  @override
  String get formFinishedTitle => 'هل اكتمل التسجيل؟';

  @override
  String get formLink => 'رابط نموذج Google';

  @override
  String get formReason => 'سبب الغياب';

  @override
  String get formSubmitted => 'سُلّم النموذج';

  @override
  String get formSubmittedNote => 'ملاحظة شخصية لك فقط.';

  @override
  String get formTime => 'الوقت';

  @override
  String get forYou => 'حسب اهتماماتي';

  @override
  String get free => 'مجانية';

  @override
  String get full => 'ممتلئة';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get fullNameHelp => 'كما تكتبه على النماذج الورقية.';

  @override
  String get getDirections => 'الاتجاهات إلى المكان';

  @override
  String googleFormBody(String host) {
    return 'سيفتح نموذج النادي على $host. بعد إرساله، ارجع إلى التطبيق لإضافة الفعالية إلى قائمتك.';
  }

  @override
  String get googleFormNote =>
      'يدير النادي التسجيل والمقاعد من خلال نموذج Google.';

  @override
  String get googleFormTitle => 'التسجيل من خلال نموذج Google';

  @override
  String get halls => 'القاعات';

  @override
  String get happeningNow => 'تحدث الآن';

  @override
  String get hasBooth => 'للفعالية ركن مؤقت';

  @override
  String get hasBoothHelp => 'حدّد مكانه على الخريطة.';

  @override
  String get howToFind => 'كيفية الوصول إلى المكان';

  @override
  String httpsNeeded(String start) {
    return 'أدخل رابطاً كاملاً يبدأ بـ $start';
  }

  @override
  String get imageTypes => 'اختر صورة PNG أو JPG أو WebP.';

  @override
  String get inactive => 'غير فعّال';

  @override
  String get inbox => 'الوارد';

  @override
  String get inPerson => 'حضورياً';

  @override
  String get interests => 'الاهتمامات';

  @override
  String get interestsHelp => 'اختياري. تساعد في عرض الفعاليات المناسبة.';

  @override
  String get isOnline => 'الفعالية عبر الإنترنت';

  @override
  String get joinWaitlist => 'الانضمام إلى قائمة الانتظار';

  @override
  String get keepListing => 'إبقاء الفعالية';

  @override
  String get language => 'اللغة';

  @override
  String get leaveWaitlist => 'مغادرة قائمة الانتظار';

  @override
  String get leaveWaitlistTitle => 'مغادرة قائمة الانتظار؟';

  @override
  String get licenses => 'تراخيص البرمجيات';

  @override
  String get link => 'رابط';

  @override
  String get linkFailed => 'تعذّر فتح الرابط';

  @override
  String get listingRemoved => 'أُزيلت الفعالية';

  @override
  String get liveCheckIn => 'تسجيل الحضور المباشر';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get locationDenied =>
      'لا يمكن عرض موقعك. اسمح بالموقع من إعدادات الهاتف.';

  @override
  String get locationNeededBody =>
      'تتحقق هذه الفعالية من قربك من المكان. يُستخدم موقعك مرة واحدة الآن، ولا يُحفظ.';

  @override
  String get locationNeededTitle => 'يلزم الموقع لتسجيل الحضور';

  @override
  String get loginLabel => 'البريد أو الرقم الجامعي';

  @override
  String get logoTooBig => 'حجم الشعار أكبر من 2 ميغابايت. اختر صورة أصغر.';

  @override
  String get manageEvent => 'إدارة الفعالية';

  @override
  String get manualCheckIn => 'سجّل يدوياً';

  @override
  String get manualCheckInTag => 'حضور مسجّل يدوياً';

  @override
  String get manualNote => 'للطالب الذي لا تعمل كاميرته أو اتصاله.';

  @override
  String get manualReasonHelp => 'يُحفظ السبب مع اسم من سجّل الحضور.';

  @override
  String mapCredit(String credit) {
    return 'بيانات الخريطة: $credit';
  }

  @override
  String get markAllRead => 'تحديد الكل كمقروء';

  @override
  String get markSubmitted => 'سُلّم النموذج الورقي';

  @override
  String get message => 'رسالة';

  @override
  String get messageHelp => 'إشعار عادي للمشاركين.';

  @override
  String meters(int n) {
    return '$n متر';
  }

  @override
  String get movePin => 'تغيير موقع الركن';

  @override
  String get mute => 'كتم القناة';

  @override
  String get mutedNote => 'كُتمت الرسائل. تصل التنبيهات المهمة دائماً.';

  @override
  String get myActivities => 'سجل الأنشطة';

  @override
  String get nameAr => 'الاسم بالعربية';

  @override
  String get nameEn => 'الاسم بالإنجليزية';

  @override
  String get nameRequired => 'أدخل الاسم الكامل';

  @override
  String get newLabel => 'جديد';

  @override
  String get newPost => 'منشور جديد';

  @override
  String get nextSteps => 'الخطوات التالية';

  @override
  String get noActivities => 'لا توجد أنشطة بعد';

  @override
  String get noActivitiesBody =>
      'بعد تسجيل حضورك في فعالية، تُحفظ بياناتها هنا.';

  @override
  String get noClubEvents => 'لا توجد فعاليات بعد';

  @override
  String get noClubEventsBody => 'أنشئ أول فعالية وأرسلها للموافقة.';

  @override
  String get noClubs => 'لا توجد أندية';

  @override
  String get noEvents => 'لا توجد فعاليات قادمة';

  @override
  String get noEventsBody => 'تظهر الفعاليات هنا بعد أن تنشرها الأندية.';

  @override
  String get noLectures => 'لا توجد محاضرات بعد';

  @override
  String get noLecturesBody => 'أضف كل محاضرة تتعارض مع وقت الفعالية.';

  @override
  String get noMapsApp => 'لا يوجد تطبيق خرائط';

  @override
  String noMapsAppBody(String point) {
    return 'ثبّت تطبيق خرائط، أو استخدم هذا الموقع: $point';
  }

  @override
  String get none => 'بدون';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get noNotificationsBody => 'تظهر هنا التذكيرات وتغييرات فعالياتك.';

  @override
  String get noOutside => 'لا توجد فعاليات خارج الجامعة حالياً';

  @override
  String get noOutsideBody => 'تضيف الإدارة هنا المسابقات والورش والمؤتمرات.';

  @override
  String get noPast => 'لا توجد فعاليات سابقة';

  @override
  String get noPlaceYet => 'لم يُحدَّد المكان بعد';

  @override
  String get noPosts => 'لا توجد رسائل بعد';

  @override
  String get noPostsOrganizer => 'أرسل أول رسالة إلى المسجّلين.';

  @override
  String get noPostsStudent => 'تظهر هنا رسائل المنظّمين وتنبيهاتهم.';

  @override
  String get noRegistrations => 'لم يسجّل أحد بعد';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get noResultsBody => 'جرّب كلمة أخرى أو تصفية أقل.';

  @override
  String get noSeatLimit => 'عدد المقاعد غير محدود';

  @override
  String get noSteps => 'لم تُكتب خطوات الوصول إلى هذه القاعة بعد.';

  @override
  String get notAssigned => 'غير معيّن';

  @override
  String get notAvailable => 'غير متوفر';

  @override
  String get nothingWaiting => 'لا توجد طلبات';

  @override
  String get nothingWaitingBody => 'تظهر هنا فعاليات الأندية واقتراحاتها.';

  @override
  String get notificationSettings => 'إعدادات الإشعارات';

  @override
  String get notificationsOff =>
      'الإشعارات متوقفة. يمكن تفعيلها من إعدادات الهاتف.';

  @override
  String get notificationsOn => 'تم تفعيل الإشعارات';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get notOnForm => 'المكان. غير مطلوب في النموذج الورقي.';

  @override
  String get notSubmitted => 'لم يُسلَّم النموذج الورقي';

  @override
  String notSubmittedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نشاط لم يُسلَّم نموذجه الورقي',
      many: '$n نشاطاً لم يُسلَّم نموذجه الورقي',
      few: '$n أنشطة لم تُسلَّم نماذجها الورقية',
      two: 'نشاطان لم يُسلَّم نموذجاهما الورقيان',
      one: 'نشاط واحد لم يُسلَّم نموذجه الورقي',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get notYet => 'ليس بعد';

  @override
  String get noUpcoming => 'لا توجد فعاليات قادمة';

  @override
  String get noUpcomingBody => 'تظهر هنا الفعاليات بعد التسجيل فيها.';

  @override
  String get noWaitlisted => 'لا توجد فعاليات في الانتظار';

  @override
  String get numberFromEmail => 'مأخوذ من بريد الجامعة، ولا يمكن تغييره.';

  @override
  String get numberNeeded => 'أدخل رقماً صحيحاً';

  @override
  String ofCapacity(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مقعد',
      many: '$n مقعداً',
      few: '$n مقاعد',
      two: 'مقعدين',
      one: 'مقعد واحد',
    );
    return 'من $_temp0';
  }

  @override
  String get officialSite => 'الموقع الرسمي';

  @override
  String officialSiteHelp(String start) {
    return 'رابط الجهة المنظّمة نفسها، ويبدأ بـ $start';
  }

  @override
  String get offlineBanner => 'لا يوجد اتصال. تُعرض آخر بيانات محفوظة.';

  @override
  String get offlineTitle => 'لا يوجد اتصال';

  @override
  String get onboardingTitle => 'بيانات الحساب';

  @override
  String get onCampus => 'داخل الجامعة';

  @override
  String get online => 'عبر الإنترنت';

  @override
  String get onWaitlist => 'اسمك في قائمة الانتظار. سيصلك إشعار عند توفر مقعد.';

  @override
  String get openForm => 'فتح النموذج';

  @override
  String get openOfficialSite => 'فتح الموقع الرسمي';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get openSite => 'فتح الموقع';

  @override
  String openSiteBody(String host) {
    return 'سيفتح الموقع $host في المتصفح. لا تديره الجامعة ولا هذا التطبيق.';
  }

  @override
  String get openSiteTitle => 'الانتقال إلى موقع خارجي';

  @override
  String optionalLabel(String label) {
    return '$label (اختياري)';
  }

  @override
  String get organizer => 'الجهة المنظّمة';

  @override
  String get outsideAsu => 'خارج الجامعة';

  @override
  String get outsideNote =>
      'تُنظَّم هذه الفعالية خارج الجامعة، ولا تدير الجامعة التسجيل فيها.';

  @override
  String get outsideSuggestions => 'اقتراحات من خارج الجامعة';

  @override
  String get partFailed => 'تعذّر تحميل جزء من الصفحة. اسحب للأسفل للتحديث.';

  @override
  String get past => 'السابقة';

  @override
  String photoOf(String place) {
    return 'صورة $place';
  }

  @override
  String get pilotNote => 'مشروع طلابي، نسخة تجريبية';

  @override
  String get pin => 'تثبيت';

  @override
  String get pinned => 'مثبّت';

  @override
  String get pinNeeded => 'حدّد موقع الركن على الخريطة';

  @override
  String get place => 'المكان';

  @override
  String get placeUnverified =>
      'لم يُتحقَّق من هذا الموقع في الجامعة بعد، وقد لا يكون دقيقاً.';

  @override
  String get points => 'النقاط';

  @override
  String get pointsByAdmin =>
      'يحدد مسؤول الكلية نقاط الفعالية وعذر الغياب عند الموافقة.';

  @override
  String pointsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نقطة',
      many: '$n نقطة',
      few: '$n نقاط',
      two: 'نقطتان',
      one: 'نقطة واحدة',
      zero: '0 نقطة',
    );
    return '$_temp0';
  }

  @override
  String get pointsHelp =>
      'من 0 إلى 100. لا يمكن تعديلها بعد بدء تسجيل الحضور.';

  @override
  String get pointsLockNote => 'حتى بدء تسجيل الحضور';

  @override
  String get pointsNotSet => 'لم تُحدَّد النقاط بعد';

  @override
  String get pointsRange => 'أدخل رقماً من 0 إلى 100';

  @override
  String get pointsRecordedNote => 'تُسجَّل في التطبيق بعد الحضور';

  @override
  String get pointsReversed => 'سُحبت النقاط';

  @override
  String get pointsReversedDone => 'سُحبت النقاط وحُفظ السبب';

  @override
  String get posted => 'أُرسل المنشور';

  @override
  String get postOptions => 'خيارات المنشور';

  @override
  String get postText => 'نص المنشور';

  @override
  String get president => 'رئيس النادي';

  @override
  String get printPdf => 'طباعة PDF';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get publish => 'نشر';

  @override
  String get publishedEditNote =>
      'الفعالية منشورة. يمكن تغيير الوقت والمكان والوصف والمقاعد، ويصل تنبيه إلى المسجّلين عند تغيير الوقت أو المكان.';

  @override
  String get qrChanges => 'يتغيّر الرمز كل 30 ثانية، فلا تفيد صورته لاحقاً.';

  @override
  String get qrLabel => 'رمز تسجيل الحضور. يمسحه الطلبة من التطبيق.';

  @override
  String get readOnlyChannel => 'يكتب المنظّمون فقط في هذه القناة.';

  @override
  String get reason => 'السبب';

  @override
  String reasonGiven(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get recordedInApp => 'مسجّلة في التطبيق';

  @override
  String get recordedInAppNote =>
      'هذه النقاط مسجّلة في التطبيق فقط. تُحتسب في الجامعة بعد تسليم النموذج الورقي وقبوله.';

  @override
  String get register => 'التسجيل في الفعالية';

  @override
  String get registered => 'مسجّل';

  @override
  String registeredCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مسجّل',
      many: '$n مسجّلاً',
      few: '$n مسجّلين',
      two: 'مسجّلان',
      one: 'مسجّل واحد',
      zero: 'لا يوجد مسجّلون',
    );
    return '$_temp0';
  }

  @override
  String get registerOnSite => 'يتم التسجيل في موقع الجهة المنظّمة.';

  @override
  String get registration => 'التسجيل';

  @override
  String get registrationCancelled => 'أُلغي التسجيل';

  @override
  String get registrationClosed => 'انتهى التسجيل';

  @override
  String get registrationsAndAttendance => 'المسجّلون والحضور';

  @override
  String get reject => 'رفض';

  @override
  String rejectedBecause(String reason) {
    return 'سبب الرفض: $reason';
  }

  @override
  String get rejectHelp => 'يصل السبب إلى النادي.';

  @override
  String get rejectTitle => 'رفض الطلب';

  @override
  String get reminders => 'التذكيرات';

  @override
  String get remindersHelp => 'قبل الفعالية بيوم وبساعة.';

  @override
  String get remove => 'إزالة';

  @override
  String get removeAdmin => 'إزالة المسؤول';

  @override
  String get removedFromSaved => 'أُزيلت من المحفوظات';

  @override
  String get removeFile => 'إزالة الملف';

  @override
  String get removeLeaderBody => 'سيفقد صلاحية إدارة النادي فوراً.';

  @override
  String removeLeaderTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get removeListing => 'إزالة الفعالية';

  @override
  String get removeListingTitle => 'إزالة هذه الفعالية من التطبيق؟';

  @override
  String removeRole(String role) {
    return 'إزالة $role';
  }

  @override
  String get removeStaff => 'إزالة الموظف';

  @override
  String get removeStaffBody => 'سيُحذف حسابه وصلاحياته، ولن يستطيع الدخول.';

  @override
  String get reportClosed => 'أُغلق البلاغ';

  @override
  String reportedBecause(String reason) {
    return 'بلاغ: $reason';
  }

  @override
  String get reportHelp => 'مثال: الرابط لا يعمل، أو الجهة غير معروفة.';

  @override
  String get reportListing => 'الإبلاغ عن هذه الفعالية';

  @override
  String get reportReason => 'سبب البلاغ';

  @override
  String get reports => 'البلاغات';

  @override
  String get reportSent => 'وصل البلاغ إلى الإدارة. شكراً لك.';

  @override
  String get reportTitle => 'الإبلاغ عن الفعالية';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get resendCode => 'إرسال رمز جديد';

  @override
  String resendIn(int n) {
    return 'رمز جديد بعد $n ث';
  }

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String reversedBecause(String reason) {
    return 'سُحبت النقاط. السبب: $reason';
  }

  @override
  String get reversePoints => 'سحب النقاط';

  @override
  String reversePointsTitle(String name) {
    return 'سحب نقاط $name';
  }

  @override
  String get review => 'مراجعة';

  @override
  String get rosterPrivacy =>
      'تظهر الأسماء والأرقام الجامعية للمنظّمين والإدارة فقط.';

  @override
  String get save => 'حفظ';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get savedOutside => 'محفوظة من خارج الجامعة';

  @override
  String get saveDraft => 'حفظ كمسودة';

  @override
  String get savedWithReminder =>
      'حُفظت. سنذكّرك قبل انتهاء التسجيل وقبل الفعالية.';

  @override
  String get scanAgain => 'إعادة المسح';

  @override
  String get scanCode => 'مسح رمز الحضور';

  @override
  String get scanHelp => 'وجّه الكاميرا نحو الرمز الظاهر على شاشة المنظّم.';

  @override
  String get searchHint => 'ابحث عن فعالية أو نادٍ';

  @override
  String seatCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مقعد',
      many: '$n مقعداً',
      few: '$n مقاعد',
      two: 'مقعدان',
      one: 'مقعد واحد',
    );
    return '$_temp0';
  }

  @override
  String get seats => 'عدد المقاعد';

  @override
  String get seatsByClub => 'يدير النادي المقاعد في نموذج Google';

  @override
  String get seatsHelp => 'اتركه فارغاً إذا كان العدد غير محدود.';

  @override
  String seatsLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بقي $n مقعد',
      many: 'بقي $n مقعداً',
      few: 'بقيت $n مقاعد',
      two: 'بقي مقعدان',
      one: 'بقي مقعد واحد',
      zero: 'لا توجد مقاعد متاحة',
    );
    return '$_temp0';
  }

  @override
  String get sendAlert => 'إرسال التنبيه';

  @override
  String get sendCode => 'إرسال رمز الدخول';

  @override
  String get sendMessage => 'إرسال الرسالة';

  @override
  String get sendReport => 'إرسال البلاغ';

  @override
  String get sendSuggestion => 'إرسال الاقتراح';

  @override
  String get sentForApproval => 'أُرسلت الفعالية للموافقة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get showMyPosition => 'عرض موقعي';

  @override
  String get showOnMap => 'عرض على الخريطة';

  @override
  String get showResults => 'عرض النتائج';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signInBody => 'لا حاجة إلى كلمة مرور. يصلك رمز على بريد الجامعة.';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutTitle => 'تسجيل الخروج؟';

  @override
  String get signPaperToo =>
      'لا يغني ذلك عن التوقيع على كشف الحضور الورقي إذا طلبه المنظّم.';

  @override
  String get staffEmail => 'بريد الموظف';

  @override
  String get staffSignIn => 'دخول الموظفين';

  @override
  String get staffWhoCanSignIn => 'الموظفون المسموح لهم بالدخول';

  @override
  String get start => 'بدء الاستخدام';

  @override
  String get starts => 'البداية';

  @override
  String get statusCancelled => 'ملغاة';

  @override
  String get statusCompleted => 'منتهية';

  @override
  String get statusDraft => 'مسودة';

  @override
  String get statusPending => 'بانتظار الموافقة';

  @override
  String get statusPublished => 'منشورة';

  @override
  String get statusRejected => 'مرفوضة';

  @override
  String get studentCheckedIn => 'سُجّل حضور الطالب';

  @override
  String get studentNumber => 'الرقم الجامعي';

  @override
  String get studentNumberInvalid => 'أدخل الرقم الجامعي بالأرقام فقط';

  @override
  String get studentSignIn => 'دخول الطلبة';

  @override
  String get submitForApproval => 'إرسال للموافقة';

  @override
  String get submittedNote =>
      'ملاحظة شخصية لتتبّع ما سلّمته. لا تصل إلى الجامعة.';

  @override
  String get submittedOnPaper => 'سُلّم النموذج الورقي';

  @override
  String get suggestionSent => 'أُرسل الاقتراح للموافقة';

  @override
  String get suggestNote => 'يراجع مسؤول الكلية الاقتراح قبل أن يظهر للطلبة.';

  @override
  String get suggestOutside => 'اقتراح فعالية خارج الجامعة';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabMap => 'الخريطة';

  @override
  String get tabMyEvents => 'فعالياتي';

  @override
  String get teamSize => 'حجم الفريق';

  @override
  String get titleAr => 'العنوان بالعربية';

  @override
  String get titleEn => 'العنوان بالإنجليزية';

  @override
  String get today => 'اليوم';

  @override
  String get type => 'النوع';

  @override
  String get typeCompetition => 'مسابقة';

  @override
  String get typeConference => 'مؤتمر';

  @override
  String get typeCultural => 'ثقافية';

  @override
  String get typeExhibition => 'معرض';

  @override
  String get typeHackathon => 'هاكاثون';

  @override
  String get typeLecture => 'محاضرة';

  @override
  String get typeOther => 'أخرى';

  @override
  String get typeSports => 'رياضية';

  @override
  String get typeVolunteering => 'تطوع';

  @override
  String get typeWorkshop => 'ورشة عمل';

  @override
  String get undoSubmitted => 'تراجع عن التسليم';

  @override
  String get universityLogo => 'شعار الجامعة';

  @override
  String get universityWide => 'على مستوى الجامعة';

  @override
  String get unmute => 'إلغاء الكتم';

  @override
  String get unmuted => 'عادت رسائل القناة';

  @override
  String get unpin => 'إلغاء التثبيت';

  @override
  String unreadCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n رسالة جديدة',
      many: '$n رسالة جديدة',
      few: '$n رسائل جديدة',
      two: 'رسالتان جديدتان',
      one: 'رسالة جديدة',
      zero: 'لا جديد',
    );
    return '$_temp0';
  }

  @override
  String get unsave => 'إزالة من المحفوظات';

  @override
  String get upcoming => 'القادمة';

  @override
  String get useGoogleForm => 'التسجيل من خلال نموذج Google';

  @override
  String get useGoogleFormHelp => 'لا يدير التطبيق المقاعد في هذه الحالة.';

  @override
  String get usePin => 'اعتماد الموقع';

  @override
  String get viewAsStudent => 'عرض كما يراها الطالب';

  @override
  String get waitingForAdmin => 'بانتظار موافقة مسؤول الكلية.';

  @override
  String get waitlisted => 'قائمة الانتظار';

  @override
  String get waitlistNote => 'عند توفر مقعد، ينتقل إليك تلقائياً ويصلك إشعار.';

  @override
  String get walkIns => 'قبول الحضور بلا تسجيل';

  @override
  String get walkInsAllowed => 'يمكن الحضور بلا تسجيل';

  @override
  String get walkInsHelp => 'يستطيع أي طالب مسح الرمز عند الباب.';

  @override
  String get whoCanJoin => 'من يستطيع المشاركة';

  @override
  String get whyNotifications =>
      'فعّل الإشعارات ليصلك تذكير قبل الفعالية، وتنبيه إذا تغيّر الوقت أو المكان.';

  @override
  String get yes => 'نعم';

  @override
  String get youAreRegistered => 'تم تسجيلك';

  @override
  String get youAreWaitlisted => 'اسمك في قائمة الانتظار';

  @override
  String get yourPosition => 'موقعك الحالي';

  @override
  String get savedToMyEvents => 'حُفظت في فعالياتي';

  @override
  String get changesSavedPending =>
      'حُفظت التغييرات. ما زالت الفعالية بانتظار الموافقة.';

  @override
  String get formSent => 'أرسلتُ النموذج';

  @override
  String get editDetails => 'تعديل البيانات';

  @override
  String get detailsSaved => 'حُفظت البيانات';

  @override
  String get cancelFormBody =>
      'ستُزال الفعالية من قائمتك، ولن تظهر لك قناتها. لإلغاء النموذج نفسه، تواصل مع النادي.';

  @override
  String get leftWaitlist => 'غادرت قائمة الانتظار';

  @override
  String get noInterestMatch => 'لا توجد فعاليات قادمة حسب اهتماماتك';

  @override
  String get showAllEvents => 'عرض كل الفعاليات';

  @override
  String get workspaceStudent => 'طالب';

  @override
  String get workspaceAdmin => 'الإدارة';

  @override
  String get account => 'الحساب';

  @override
  String get switchTo => 'التبديل إلى';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeSystem => 'مثل الهاتف';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get yourData => 'بياناتك';

  @override
  String get yourDataBody =>
      'حذف الحساب يزيل اسمك وتسجيلاتك وسجل فعالياتك من التطبيق.';

  @override
  String get tabInbox => 'الوارد';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabEvents => 'الفعاليات';

  @override
  String get tabClub => 'النادي';

  @override
  String get tabReview => 'المراجعة';

  @override
  String get tabClubs => 'الأندية';

  @override
  String get tabPeople => 'الأشخاص';

  @override
  String hello(String name) {
    return 'أهلاً $name';
  }

  @override
  String get search => 'البحث';

  @override
  String get nextUp => 'التالية لك';

  @override
  String get startsSoon => 'قريباً';

  @override
  String get directions => 'الطريق';

  @override
  String get details => 'التفاصيل';

  @override
  String get checkedInStatus => 'سجّلت حضورك';

  @override
  String dayEvents(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فعالية',
      many: '$n فعالية',
      few: '$n فعاليات',
      two: 'فعاليتان',
      one: 'فعالية واحدة',
      zero: 'لا فعاليات',
    );
    return '$_temp0';
  }

  @override
  String get nothingOnDay => 'لا توجد فعاليات أخرى في هذا اليوم';

  @override
  String get laterEvents => 'بعد ذلك';

  @override
  String get howToGetThere => 'كيف تصل؟';

  @override
  String get stepsWithPictures => 'خطوات بالصور من أقرب بوابة';

  @override
  String get mapAndGoogle => 'الموقع على الخريطة وخرائط Google';

  @override
  String get includesExcuse => 'تشمل عذر غياب عن محاضراتك';

  @override
  String get attendedTab => 'حضرتها';

  @override
  String get notAttended => 'لم تحضرها';

  @override
  String get eventsAttended => 'الفعاليات التي حضرتها';

  @override
  String pointsWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'نقطة',
      many: 'نقطة',
      few: 'نقاط',
      two: 'نقطة',
      one: 'نقطة',
      zero: 'نقطة',
    );
    return '$_temp0';
  }

  @override
  String recordedFrom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فعالية',
      many: '$n فعالية',
      few: '$n فعاليات',
      two: 'فعاليتين',
      one: 'فعالية واحدة',
      zero: '0 فعالية',
    );
    return 'مسجّلة في التطبيق من $_temp0';
  }

  @override
  String formsLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بقي $n نموذج',
      many: 'بقي $n نموذجاً',
      few: 'بقيت $n نماذج',
      two: 'بقي نموذجان',
      one: 'بقي نموذج واحد',
      zero: 'لا نماذج متبقية',
    );
    return '$_temp0';
  }

  @override
  String get formsReady => 'البيانات جاهزة للنسخ';

  @override
  String get begin => 'ابدأ';

  @override
  String get handedIn => 'سُلّمت';

  @override
  String get notHandedIn => 'لم تُسلّم';

  @override
  String get paperForm => 'بيانات النموذج الورقي';

  @override
  String get checkedInNote =>
      'حُفظت في فعالياتك. بعد الفعالية، انسخ بياناتها إلى نموذج النقاط الورقي.';

  @override
  String get showMyEvents => 'عرض فعالياتي';

  @override
  String timeLine(String time) {
    return 'الساعة $time';
  }

  @override
  String wayTo(String place) {
    return 'الطريق إلى $place';
  }

  @override
  String walkMinutes(String place, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دقيقة',
      many: '$n دقيقة',
      few: '$n دقائق',
      two: 'دقيقتين',
      one: 'دقيقة',
      zero: '0 دقيقة',
    );
    return '$place، نحو $_temp0 مشياً';
  }

  @override
  String get whereFrom => 'من أين تبدأ؟';

  @override
  String get fromFaculty => 'كليتي';

  @override
  String get fromParking => 'موقف السيارات';

  @override
  String get stepFree => 'طريق بلا درج';

  @override
  String get startWalking => 'ابدأ المشي';

  @override
  String get googleMaps => 'خرائط Google';

  @override
  String stepOf(int i, int n) {
    return '$i من $n';
  }

  @override
  String get nextStep => 'التالي';

  @override
  String get previousStep => 'السابق';

  @override
  String get closeSteps => 'إغلاق الخطوات';

  @override
  String get cantFind => 'لم أجد المكان';

  @override
  String get stepsUnverified =>
      'لم يُجرّب هذا الطريق في الجامعة بعد، وقد لا يكون دقيقاً.';

  @override
  String get noStepsUseMap =>
      'لم تُكتب خطوات الوصول إلى هذا المكان بعد. استخدم الخريطة أو خرائط Google.';

  @override
  String get askInChannel => 'اسأل المنظّمين في قناة الفعالية';

  @override
  String get mapList => 'عرض كقائمة';

  @override
  String get mapView => 'عرض الخريطة';

  @override
  String get places => 'الأماكن';

  @override
  String get startCheckIn => 'ابدأ تسجيل الحضور';

  @override
  String get attendanceList => 'الحضور';

  @override
  String get needsAttention => 'يحتاج إلى انتباهك';

  @override
  String get cameWord => 'حضروا';

  @override
  String outOf(int n) {
    return 'من $n';
  }

  @override
  String get nothingNeedsYou => 'لا شيء يحتاج إلى انتباهك الآن';

  @override
  String get noEventNow => 'لا فعالية قادمة للنادي';

  @override
  String get missingPlace => 'ينقصها المكان';

  @override
  String get notSentYet => 'لم تُرسل للموافقة بعد';

  @override
  String get waitingReply => 'تنتظر رد المسؤول';

  @override
  String get registeredWord => 'مسجّلون';

  @override
  String get seatsWord => 'المقاعد';

  @override
  String get attendedWord => 'حضروا';

  @override
  String get unlimited => 'بلا حد';

  @override
  String get otherToday => 'فعاليات أخرى قريبة';

  @override
  String get stepWhat => 'ما الفعالية؟';

  @override
  String get stepWhen => 'الموعد والمكان';

  @override
  String get stepRegistration => 'التسجيل';

  @override
  String get stepPreview => 'المعاينة';

  @override
  String get previewNote => 'هكذا يراها الطلبة. راجعها ثم أرسلها.';

  @override
  String get continueStep => 'متابعة';

  @override
  String get draftRestored => 'أعدنا آخر ما كتبته.';

  @override
  String get startOver => 'البدء من جديد';

  @override
  String get savedOnPhone => 'يُحفظ ما تكتبه على هذا الهاتف تلقائياً.';

  @override
  String get coverPhoto => 'صورة الغلاف';

  @override
  String get coverHelp => 'اختيارية. بلا صورة، نعرض رسمة حسب نوع الفعالية.';

  @override
  String get chooseCover => 'اختيار صورة';

  @override
  String get removeCover => 'إزالة الصورة';

  @override
  String get coverTooBig => 'الصورة أكبر من 5 م.ب. اختر صورة أصغر.';

  @override
  String waitingDecisions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n طلب ينتظر قرارك',
      many: '$n طلباً ينتظر قرارك',
      few: '$n طلبات تنتظر قرارك',
      two: 'طلبان ينتظران قرارك',
      one: 'طلب واحد ينتظر قرارك',
      zero: 'لا طلبات تنتظر قرارك',
    );
    return '$_temp0';
  }

  @override
  String requestOf(int i, int n) {
    return 'الطلب $i من $n';
  }

  @override
  String createdAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'قبل $n يوم',
      many: 'قبل $n يوماً',
      few: 'قبل $n أيام',
      two: 'قبل يومين',
      one: 'أمس',
      zero: 'اليوم',
    );
    return 'أُنشئت $_temp0';
  }

  @override
  String get dateLabel => 'الموعد';

  @override
  String placeClash(String title, String time) {
    return 'المكان محجوز لفعالية أخرى: $title، حتى $time';
  }

  @override
  String get attendancePoints => 'نقاط الحضور';

  @override
  String get fewer => 'نقاط أقل';

  @override
  String get more => 'نقاط أكثر';

  @override
  String get typePoints => 'كتابة عدد النقاط';

  @override
  String get setPointsFirst => 'حدّد النقاط قبل الموافقة. الصفر مقبول.';

  @override
  String get reasonPlace => 'المكان غير متاح في هذا الموعد.';

  @override
  String get reasonDate => 'الموعد يتعارض مع الامتحانات.';

  @override
  String get reasonInfo => 'المعلومات ناقصة. أضف وصفاً أوضح.';

  @override
  String get allFaculties => 'كل الكليات';

  @override
  String get outsideSuggestion => 'اقتراح من خارج الجامعة';

  @override
  String get reportedListing => 'بلاغ عن فعالية';

  @override
  String get pickRequest => 'اختر طلباً من القائمة';

  @override
  String get yourClubs => 'أندية كليتك';

  @override
  String get removeAdminBody => 'يفقد صلاحيات الإدارة لهذه الكلية فوراً.';

  @override
  String stepReached(int i, int n, String name) {
    return 'الخطوة $i من $n: $name';
  }

  @override
  String get suggestOutsideHelp => 'مسابقة أو ورشة خارج الجامعة تفيد الطلبة';

  @override
  String get noAbout => 'لا يوجد وصف للنادي بعد';

  @override
  String get commonReasons => 'أسباب شائعة';

  @override
  String get requestList => 'كل الطلبات';

  @override
  String get oneRequest => 'عرض طلب واحد';

  @override
  String get noOutsideAdmin => 'لا توجد فعاليات من خارج الجامعة';

  @override
  String get notSetYet => 'غير محددة';

  @override
  String endsAtTime(String time) {
    return 'تنتهي $time';
  }

  @override
  String untilTime(String time) {
    return 'حتى $time';
  }

  @override
  String get fromGate => 'البوابة الرئيسية';

  @override
  String daysLeftShort(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'باقي $n يوم',
      many: 'باقي $n يوماً',
      few: 'باقي $n أيام',
      two: 'باقي يومان',
      one: 'باقي يوم',
      zero: 'آخر يوم',
    );
    return '$_temp0';
  }
}
