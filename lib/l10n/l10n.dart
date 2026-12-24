import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'l10n_ar.dart';
import 'l10n_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'Campus Events'**
  String get appTitle;

  /// No description provided for @about.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get about;

  /// No description provided for @aboutBody.
  ///
  /// In ar, this message translates to:
  /// **'يجمع التطبيق فعاليات الجامعة في مكان واحد: التسجيل، والوصول إلى المكان، وتسجيل الحضور، وحفظ بيانات النشاط لتعبئة النموذج الورقي.'**
  String get aboutBody;

  /// No description provided for @aboutClub.
  ///
  /// In ar, this message translates to:
  /// **'نبذة عن النادي'**
  String get aboutClub;

  /// No description provided for @aboutEvent.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get aboutEvent;

  /// No description provided for @absenceDetails.
  ///
  /// In ar, this message translates to:
  /// **'بيانات نموذج الغياب'**
  String get absenceDetails;

  /// No description provided for @absenceExcused.
  ///
  /// In ar, this message translates to:
  /// **'تشمل عذر غياب'**
  String get absenceExcused;

  /// No description provided for @absenceExcusedHelp.
  ///
  /// In ar, this message translates to:
  /// **'تتيح للطلبة تجهيز بيانات نموذج الغياب.'**
  String get absenceExcusedHelp;

  /// No description provided for @absenceNotAvailable.
  ///
  /// In ar, this message translates to:
  /// **'لا تشمل هذه الفعالية عذر غياب'**
  String get absenceNotAvailable;

  /// No description provided for @absenceNote.
  ///
  /// In ar, this message translates to:
  /// **'هذه البيانات لمساعدتك في تعبئة النموذج الورقي. لا يُحتسب الغياب بعذر إلا بعد أن تقبل الجامعة النموذج الموقّع.'**
  String get absenceNote;

  /// No description provided for @absenceStep1.
  ///
  /// In ar, this message translates to:
  /// **'انسخ البيانات إلى نموذج الغياب الورقي.'**
  String get absenceStep1;

  /// No description provided for @absenceStep2.
  ///
  /// In ar, this message translates to:
  /// **'اطلب توقيع مدرّس المادة قبل موعد الفعالية.'**
  String get absenceStep2;

  /// No description provided for @absenceStep3.
  ///
  /// In ar, this message translates to:
  /// **'سلّم النموذج الموقّع إلى السكرتيرة قبل موعد الفعالية.'**
  String get absenceStep3;

  /// No description provided for @activeClub.
  ///
  /// In ar, this message translates to:
  /// **'النادي فعّال'**
  String get activeClub;

  /// No description provided for @activeClubHelp.
  ///
  /// In ar, this message translates to:
  /// **'لا يستطيع النادي غير الفعّال إضافة فعاليات.'**
  String get activeClubHelp;

  /// No description provided for @add.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get add;

  /// No description provided for @addAdmin.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مسؤول'**
  String get addAdmin;

  /// No description provided for @addAdminFor.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مسؤول: {name}'**
  String addAdminFor(String name);

  /// No description provided for @addAdminHelp.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون الشخص قد دخل إلى التطبيق مرة واحدة على الأقل.'**
  String get addAdminHelp;

  /// No description provided for @addClub.
  ///
  /// In ar, this message translates to:
  /// **'إضافة نادٍ'**
  String get addClub;

  /// No description provided for @addFaculty.
  ///
  /// In ar, this message translates to:
  /// **'إضافة كلية'**
  String get addFaculty;

  /// No description provided for @addLecture.
  ///
  /// In ar, this message translates to:
  /// **'إضافة محاضرة'**
  String get addLecture;

  /// No description provided for @addOutside.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فعالية خارج الجامعة'**
  String get addOutside;

  /// No description provided for @addStaff.
  ///
  /// In ar, this message translates to:
  /// **'إضافة موظف'**
  String get addStaff;

  /// No description provided for @addStaffHelp.
  ///
  /// In ar, this message translates to:
  /// **'يستطيع صاحب هذا البريد الدخول إلى التطبيق.'**
  String get addStaffHelp;

  /// No description provided for @adminCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{لا يوجد مسؤول} one{مسؤول واحد} two{مسؤولان} few{{n} مسؤولين} many{{n} مسؤولاً} other{{n} مسؤول}}'**
  String adminCount(int n);

  /// No description provided for @alert.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه'**
  String get alert;

  /// No description provided for @alertHelp.
  ///
  /// In ar, this message translates to:
  /// **'لتغيير مهم مثل القاعة أو الإلغاء. يصل إلى الجميع حتى من أوقف رسائل القناة.'**
  String get alertHelp;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @allowNotifications.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الإشعارات'**
  String get allowNotifications;

  /// No description provided for @alreadyIn.
  ///
  /// In ar, this message translates to:
  /// **'حضورك مسجّل'**
  String get alreadyIn;

  /// No description provided for @alwaysInInbox.
  ///
  /// In ar, this message translates to:
  /// **'تصل تغييرات الوقت والمكان والإلغاء إلى صندوق الإشعارات دائماً.'**
  String get alwaysInInbox;

  /// No description provided for @anyDate.
  ///
  /// In ar, this message translates to:
  /// **'أي تاريخ'**
  String get anyDate;

  /// No description provided for @approvals.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الموافقة'**
  String get approvals;

  /// No description provided for @approve.
  ///
  /// In ar, this message translates to:
  /// **'موافقة'**
  String get approve;

  /// No description provided for @approveAndPublish.
  ///
  /// In ar, this message translates to:
  /// **'موافقة ونشر'**
  String get approveAndPublish;

  /// No description provided for @approveEvent.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة على الفعالية'**
  String get approveEvent;

  /// No description provided for @approveOutsideTitle.
  ///
  /// In ar, this message translates to:
  /// **'نشر هذه الفعالية؟'**
  String get approveOutsideTitle;

  /// No description provided for @askOrganizer.
  ///
  /// In ar, this message translates to:
  /// **'يستطيع المنظّم تسجيل حضورك يدوياً.'**
  String get askOrganizer;

  /// No description provided for @assign.
  ///
  /// In ar, this message translates to:
  /// **'تعيين'**
  String get assign;

  /// No description provided for @assignHelp.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون الطالب قد دخل إلى التطبيق مرة واحدة على الأقل.'**
  String get assignHelp;

  /// No description provided for @assignRole.
  ///
  /// In ar, this message translates to:
  /// **'تعيين {role}'**
  String assignRole(String role);

  /// No description provided for @attachFile.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق ملف أو صورة'**
  String get attachFile;

  /// No description provided for @attended.
  ///
  /// In ar, this message translates to:
  /// **'تم الحضور'**
  String get attended;

  /// No description provided for @attendedAction.
  ///
  /// In ar, this message translates to:
  /// **'تم الحضور. عرض سجل الأنشطة'**
  String get attendedAction;

  /// No description provided for @attendedOf.
  ///
  /// In ar, this message translates to:
  /// **'حضر {came} من {total}'**
  String attendedOf(int came, int total);

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @boothName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الركن'**
  String get boothName;

  /// No description provided for @boothPin.
  ///
  /// In ar, this message translates to:
  /// **'موقع الركن'**
  String get boothPin;

  /// No description provided for @browseEvents.
  ///
  /// In ar, this message translates to:
  /// **'تصفّح الفعاليات'**
  String get browseEvents;

  /// No description provided for @byOrganizer.
  ///
  /// In ar, this message translates to:
  /// **'تنظيم: {name}'**
  String byOrganizer(String name);

  /// No description provided for @cameraDenied.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مسح الرمز إلى الكاميرا. يمكن السماح بها من الإعدادات، أو طلب التسجيل اليدوي من المنظّم.'**
  String get cameraDenied;

  /// No description provided for @cameraFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تشغيل الكاميرا'**
  String get cameraFailed;

  /// No description provided for @campusMap.
  ///
  /// In ar, this message translates to:
  /// **'خريطة الجامعة'**
  String get campusMap;

  /// No description provided for @cancelEvent.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الفعالية'**
  String get cancelEvent;

  /// No description provided for @cancelEventBody.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{لم يسجّل أحد بعد.} one{سيصل إشعار إلى طالب واحد مسجّل.} two{سيصل إشعار إلى طالبين مسجّلين.} few{سيصل إشعار إلى {n} طلاب مسجّلين.} many{سيصل إشعار إلى {n} طالباً مسجّلاً.} other{سيصل إشعار إلى {n} طالب مسجّل.}} لا يمكن التراجع عن الإلغاء.'**
  String cancelEventBody(int n);

  /// No description provided for @cancelEventTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء هذه الفعالية؟'**
  String get cancelEventTitle;

  /// No description provided for @cancelRegistration.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التسجيل'**
  String get cancelRegistration;

  /// No description provided for @cancelRegistrationBody.
  ///
  /// In ar, this message translates to:
  /// **'سيذهب المقعد إلى أول اسم في قائمة الانتظار، ولن تظهر لك قناة الفعالية.'**
  String get cancelRegistrationBody;

  /// No description provided for @cancelRegistrationTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التسجيل؟'**
  String get cancelRegistrationTitle;

  /// No description provided for @changeLogo.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الشعار'**
  String get changeLogo;

  /// No description provided for @changePoints.
  ///
  /// In ar, this message translates to:
  /// **'تعديل النقاط'**
  String get changePoints;

  /// No description provided for @changesLive.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت التغييرات وظهرت للطلبة'**
  String get changesLive;

  /// No description provided for @channel.
  ///
  /// In ar, this message translates to:
  /// **'قناة الفعالية'**
  String get channel;

  /// No description provided for @channelMessages.
  ///
  /// In ar, this message translates to:
  /// **'رسائل القنوات'**
  String get channelMessages;

  /// No description provided for @channelMessagesHelp.
  ///
  /// In ar, this message translates to:
  /// **'الرسائل العادية من منظّمي فعالياتك.'**
  String get channelMessagesHelp;

  /// No description provided for @checkDistance.
  ///
  /// In ar, this message translates to:
  /// **'التحقق من القرب من المكان'**
  String get checkDistance;

  /// No description provided for @checkDistanceHelp.
  ///
  /// In ar, this message translates to:
  /// **'يُطلب موقع الهاتف مرة واحدة عند تسجيل الحضور، ولا يُحفظ.'**
  String get checkDistanceHelp;

  /// No description provided for @checkedIn.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل حضورك'**
  String get checkedIn;

  /// No description provided for @checkedInCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{لا يوجد حضور بعد} one{حضر طالب واحد} two{حضر طالبان} few{حضر {n} طلاب} many{حضر {n} طالباً} other{حضر {n} طالب}}'**
  String checkedInCount(int n);

  /// No description provided for @checkForm.
  ///
  /// In ar, this message translates to:
  /// **'بعض الحقول تحتاج إلى مراجعة'**
  String get checkForm;

  /// No description provided for @checkIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل حضورك'**
  String get checkIn;

  /// No description provided for @checkInFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسجَّل الحضور'**
  String get checkInFailed;

  /// No description provided for @checkInHours.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الحضور: {range}'**
  String checkInHours(String range);

  /// No description provided for @checkInStudent.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل حضور الطالب'**
  String get checkInStudent;

  /// No description provided for @checkInTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت الحضور'**
  String get checkInTime;

  /// No description provided for @checkOrganizer.
  ///
  /// In ar, this message translates to:
  /// **'قبل النشر، تأكّد أن الجهة المنظّمة حقيقية وأن الرابط هو الرابط الرسمي.'**
  String get checkOrganizer;

  /// No description provided for @city.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get city;

  /// No description provided for @clearFilters.
  ///
  /// In ar, this message translates to:
  /// **'مسح التصفية'**
  String get clearFilters;

  /// No description provided for @club.
  ///
  /// In ar, this message translates to:
  /// **'النادي'**
  String get club;

  /// No description provided for @clubEvents.
  ///
  /// In ar, this message translates to:
  /// **'فعاليات الأندية'**
  String get clubEvents;

  /// No description provided for @clubs.
  ///
  /// In ar, this message translates to:
  /// **'الأندية'**
  String get clubs;

  /// No description provided for @codeGoesTo.
  ///
  /// In ar, this message translates to:
  /// **'سيصل الرمز إلى {email}'**
  String codeGoesTo(String email);

  /// No description provided for @codeHelp.
  ///
  /// In ar, this message translates to:
  /// **'لم يصل الرمز؟ قد يكون في البريد غير المرغوب فيه. تنتهي صلاحية الرمز بعد 10 دقائق.'**
  String get codeHelp;

  /// No description provided for @codeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الرمز مكوّن من 6 أرقام'**
  String get codeInvalid;

  /// No description provided for @codeLabel.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدخول'**
  String get codeLabel;

  /// No description provided for @codeSentAgain.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل رمز جديد'**
  String get codeSentAgain;

  /// No description provided for @codeSentTo.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل رمز من 6 أرقام إلى {email}'**
  String codeSentTo(String email);

  /// No description provided for @codeTitle.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدخول'**
  String get codeTitle;

  /// No description provided for @contact.
  ///
  /// In ar, this message translates to:
  /// **'وسيلة التواصل'**
  String get contact;

  /// No description provided for @contactClub.
  ///
  /// In ar, this message translates to:
  /// **'نسخ وسيلة التواصل مع النادي'**
  String get contactClub;

  /// No description provided for @contactHelp.
  ///
  /// In ar, this message translates to:
  /// **'بريد أو حساب النادي. يظهر للطلبة، فلا تكتب رقماً شخصياً.'**
  String get contactHelp;

  /// No description provided for @continueAction.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueAction;

  /// No description provided for @copied.
  ///
  /// In ar, this message translates to:
  /// **'تم النسخ'**
  String get copied;

  /// No description provided for @copyAll.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الكل'**
  String get copyAll;

  /// No description provided for @copyField.
  ///
  /// In ar, this message translates to:
  /// **'نسخ {field}'**
  String copyField(String field);

  /// No description provided for @copyLocation.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الموقع'**
  String get copyLocation;

  /// No description provided for @copyToForm.
  ///
  /// In ar, this message translates to:
  /// **'انقل هذه البيانات إلى النموذج الورقي'**
  String get copyToForm;

  /// No description provided for @courseName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المادة'**
  String get courseName;

  /// No description provided for @courseNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم المادة'**
  String get courseNumber;

  /// No description provided for @createEvent.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء فعالية'**
  String get createEvent;

  /// No description provided for @daysLeft.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{ينتهي التسجيل اليوم} one{باقي يوم واحد للتسجيل} two{باقي يومان للتسجيل} few{باقي {n} أيام للتسجيل} many{باقي {n} يوماً للتسجيل} other{باقي {n} يوم للتسجيل}}'**
  String daysLeft(int n);

  /// No description provided for @deadline.
  ///
  /// In ar, this message translates to:
  /// **'آخر موعد للتسجيل'**
  String get deadline;

  /// No description provided for @deadlineBeforeEnd.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون آخر موعد للتسجيل قبل نهاية الفعالية'**
  String get deadlineBeforeEnd;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف حسابك وتسجيلاتك وسجل أنشطتك نهائياً. لا يمكن التراجع عن ذلك.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب؟'**
  String get deleteAccountTitle;

  /// No description provided for @deleteFacultyBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف كلية مرتبطة بأندية أو فعاليات.'**
  String get deleteFacultyBody;

  /// No description provided for @deleteFacultyTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذه الكلية؟'**
  String get deleteFacultyTitle;

  /// No description provided for @deleteLectureTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف بيانات هذه المحاضرة؟'**
  String get deleteLectureTitle;

  /// No description provided for @deletePostTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذا المنشور؟'**
  String get deletePostTitle;

  /// No description provided for @deputy.
  ///
  /// In ar, this message translates to:
  /// **'نائب الرئيس'**
  String get deputy;

  /// No description provided for @descriptionAr.
  ///
  /// In ar, this message translates to:
  /// **'الوصف بالعربية'**
  String get descriptionAr;

  /// No description provided for @descriptionEn.
  ///
  /// In ar, this message translates to:
  /// **'الوصف بالإنجليزية'**
  String get descriptionEn;

  /// No description provided for @distanceMeters.
  ///
  /// In ar, this message translates to:
  /// **'المسافة المسموحة (متر)'**
  String get distanceMeters;

  /// No description provided for @distanceRange.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقماً من 30 إلى 2000'**
  String get distanceRange;

  /// No description provided for @doctorName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الدكتور'**
  String get doctorName;

  /// No description provided for @done.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// No description provided for @draftSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت المسودة'**
  String get draftSaved;

  /// No description provided for @dropPin.
  ///
  /// In ar, this message translates to:
  /// **'تحديد موقع الركن'**
  String get dropPin;

  /// No description provided for @dropPinHelp.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الخريطة في مكان الركن.'**
  String get dropPinHelp;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @editClub.
  ///
  /// In ar, this message translates to:
  /// **'تعديل النادي'**
  String get editClub;

  /// No description provided for @edited.
  ///
  /// In ar, this message translates to:
  /// **'معدّل'**
  String get edited;

  /// No description provided for @editEvent.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الفعالية'**
  String get editEvent;

  /// No description provided for @editListing.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الفعالية'**
  String get editListing;

  /// No description provided for @editPost.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المنشور'**
  String get editPost;

  /// No description provided for @emailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريداً صحيحاً، مثل name@example.com'**
  String get emailInvalid;

  /// No description provided for @endAfterStart.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تكون النهاية بعد البداية'**
  String get endAfterStart;

  /// No description provided for @ends.
  ///
  /// In ar, this message translates to:
  /// **'النهاية'**
  String get ends;

  /// No description provided for @errAlreadyAttended.
  ///
  /// In ar, this message translates to:
  /// **'حضورك مسجّل، فلا يمكن إلغاء التسجيل.'**
  String get errAlreadyAttended;

  /// No description provided for @errAlreadyCheckedIn.
  ///
  /// In ar, this message translates to:
  /// **'الحضور مسجّل سابقاً، والنقاط محفوظة.'**
  String get errAlreadyCheckedIn;

  /// No description provided for @errAlreadyReversed.
  ///
  /// In ar, this message translates to:
  /// **'سُحبت هذه النقاط سابقاً.'**
  String get errAlreadyReversed;

  /// No description provided for @errCannotCheckInSelf.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك تسجيل حضورك بنفسك. اطلب ذلك من منظّم آخر.'**
  String get errCannotCheckInSelf;

  /// No description provided for @errCannotRemoveSelf.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك إزالة حسابك من هنا.'**
  String get errCannotRemoveSelf;

  /// No description provided for @errCannotReviewOwnEvent.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك الموافقة على فعالية أضفتها. يراجعها مسؤول آخر.'**
  String get errCannotReviewOwnEvent;

  /// No description provided for @errCapacityBelowRegistered.
  ///
  /// In ar, this message translates to:
  /// **'عدد المسجّلين أكبر من عدد المقاعد الجديد. أدخل رقماً أكبر.'**
  String get errCapacityBelowRegistered;

  /// No description provided for @errCheckInClosed.
  ///
  /// In ar, this message translates to:
  /// **'انتهى وقت تسجيل الحضور لهذه الفعالية.'**
  String get errCheckInClosed;

  /// No description provided for @errCheckInNotOpen.
  ///
  /// In ar, this message translates to:
  /// **'لم يبدأ تسجيل الحضور بعد. اسأل المنظّم عن موعد بدئه.'**
  String get errCheckInNotOpen;

  /// No description provided for @errCodeWrong.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير صحيح أو انتهت صلاحيته. راجع الرمز أو اطلب رمزاً جديداً.'**
  String get errCodeWrong;

  /// No description provided for @errDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'هذه البيانات موجودة سابقاً.'**
  String get errDuplicate;

  /// No description provided for @errEmailNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد غير مسموح به. يلزم بريد الجامعة، أو بريد أضافته الإدارة للموظفين.'**
  String get errEmailNotAllowed;

  /// No description provided for @errEventEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهت هذه الفعالية.'**
  String get errEventEnded;

  /// No description provided for @errEventHasAttendance.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل حضور في هذه الفعالية، فلا يمكن إلغاؤها.'**
  String get errEventHasAttendance;

  /// No description provided for @errEventInPast.
  ///
  /// In ar, this message translates to:
  /// **'وقت الفعالية في الماضي. اختر وقتاً قادماً.'**
  String get errEventInPast;

  /// No description provided for @errEventIsClosed.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الفعالية أو أُلغيت، فلا يمكن تعديلها.'**
  String get errEventIsClosed;

  /// No description provided for @errEventNotOpen.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل غير متاح لهذه الفعالية.'**
  String get errEventNotOpen;

  /// No description provided for @errFacultyRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب اختيار الكلية.'**
  String get errFacultyRequired;

  /// No description provided for @errLocationRequired.
  ///
  /// In ar, this message translates to:
  /// **'تتحقق هذه الفعالية من القرب من المكان. اسمح بالموقع ثم أعد المسح.'**
  String get errLocationRequired;

  /// No description provided for @errNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'لا يملك حسابك صلاحية لذلك.'**
  String get errNotAllowed;

  /// No description provided for @errNotRegistered.
  ///
  /// In ar, this message translates to:
  /// **'لم تسجّل في هذه الفعالية، ولا تقبل حضوراً بلا تسجيل.'**
  String get errNotRegistered;

  /// No description provided for @errOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال. تحقّق من الإنترنت ثم حاول مرة أخرى.'**
  String get errOffline;

  /// No description provided for @errOnlySuperAdminMovesClubs.
  ///
  /// In ar, this message translates to:
  /// **'المسؤول العام وحده ينقل النادي إلى كلية أخرى.'**
  String get errOnlySuperAdminMovesClubs;

  /// No description provided for @errorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر عرض الصفحة'**
  String get errorTitle;

  /// No description provided for @errPlaceRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب اختيار مكان أو تحديد موقع ركن.'**
  String get errPlaceRequired;

  /// No description provided for @errPointsLocked.
  ///
  /// In ar, this message translates to:
  /// **'بدأ تسجيل الحضور، فلا يمكن تعديل النقاط.'**
  String get errPointsLocked;

  /// No description provided for @errPointsRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب تحديد النقاط قبل الموافقة. يمكن أن تكون 0.'**
  String get errPointsRequired;

  /// No description provided for @errProfileIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'أكمل بياناتك أولاً: الاسم والكلية.'**
  String get errProfileIncomplete;

  /// No description provided for @errReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب كتابة السبب.'**
  String get errReasonRequired;

  /// No description provided for @errRegistrationTypeLocked.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير طريقة التسجيل بعد النشر.'**
  String get errRegistrationTypeLocked;

  /// No description provided for @errSignedOut.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة. سجّل الدخول من جديد.'**
  String get errSignedOut;

  /// No description provided for @errStudentNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب بهذا الرقم الجامعي. يجب أن يدخل الطالب إلى التطبيق أولاً.'**
  String get errStudentNotFound;

  /// No description provided for @errStudentsOnly.
  ///
  /// In ar, this message translates to:
  /// **'هذه الخطوة للطلبة فقط.'**
  String get errStudentsOnly;

  /// No description provided for @errTokenExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية الرمز. امسح الرمز الظاهر الآن.'**
  String get errTokenExpired;

  /// No description provided for @errTokenInvalid.
  ///
  /// In ar, this message translates to:
  /// **'هذا ليس رمز حضور صالحاً. امسح الرمز الظاهر على شاشة المنظّم.'**
  String get errTokenInvalid;

  /// No description provided for @errTooFar.
  ///
  /// In ar, this message translates to:
  /// **'موقعك بعيد عن مكان الفعالية. اقترب ثم أعد المسح.'**
  String get errTooFar;

  /// No description provided for @errTooManyTries.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر دقيقة ثم حاول مرة أخرى.'**
  String get errTooManyTries;

  /// No description provided for @errUnknown.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. حاول مرة أخرى.'**
  String get errUnknown;

  /// No description provided for @errUserNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب بهذه البيانات. يجب أن يدخل الشخص إلى التطبيق أولاً.'**
  String get errUserNotFound;

  /// No description provided for @errWrongSource.
  ///
  /// In ar, this message translates to:
  /// **'تستخدم هذه الفعالية طريقة تسجيل أخرى. حدّث الصفحة.'**
  String get errWrongSource;

  /// No description provided for @errWrongStatus.
  ///
  /// In ar, this message translates to:
  /// **'تغيّرت حالة هذا الطلب. حدّث الصفحة.'**
  String get errWrongStatus;

  /// No description provided for @eventCancelled.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت هذه الفعالية'**
  String get eventCancelled;

  /// No description provided for @eventDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الفعالية'**
  String get eventDetails;

  /// No description provided for @eventEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهت هذه الفعالية'**
  String get eventEnded;

  /// No description provided for @eventPublished.
  ///
  /// In ar, this message translates to:
  /// **'نُشرت الفعالية'**
  String get eventPublished;

  /// No description provided for @eventRejected.
  ///
  /// In ar, this message translates to:
  /// **'رُفض الطلب وأُرسل السبب'**
  String get eventRejected;

  /// No description provided for @exportCsv.
  ///
  /// In ar, this message translates to:
  /// **'تصدير CSV'**
  String get exportCsv;

  /// No description provided for @exportNote.
  ///
  /// In ar, this message translates to:
  /// **'يحتوي الملف على أسماء وأرقام جامعية. لا تشاركه إلا مع الجهة المسؤولة.'**
  String get exportNote;

  /// No description provided for @faculties.
  ///
  /// In ar, this message translates to:
  /// **'الكليات'**
  String get faculties;

  /// No description provided for @facultiesAndAdmins.
  ///
  /// In ar, this message translates to:
  /// **'الكليات والمسؤولون'**
  String get facultiesAndAdmins;

  /// No description provided for @faculty.
  ///
  /// In ar, this message translates to:
  /// **'الكلية'**
  String get faculty;

  /// No description provided for @facultyOnForm.
  ///
  /// In ar, this message translates to:
  /// **'الكلية المنظّمة'**
  String get facultyOnForm;

  /// No description provided for @facultyRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر الكلية'**
  String get facultyRequired;

  /// No description provided for @fee.
  ///
  /// In ar, this message translates to:
  /// **'رسوم المشاركة'**
  String get fee;

  /// No description provided for @feeHelp.
  ///
  /// In ar, this message translates to:
  /// **'بالدينار الأردني. اتركه فارغاً إذا كانت مجانية.'**
  String get feeHelp;

  /// No description provided for @feeJod.
  ///
  /// In ar, this message translates to:
  /// **'{amount} دينار'**
  String feeJod(String amount);

  /// No description provided for @field.
  ///
  /// In ar, this message translates to:
  /// **'المجال'**
  String get field;

  /// No description provided for @fieldBusiness.
  ///
  /// In ar, this message translates to:
  /// **'الأعمال'**
  String get fieldBusiness;

  /// No description provided for @fieldDesign.
  ///
  /// In ar, this message translates to:
  /// **'التصميم'**
  String get fieldDesign;

  /// No description provided for @fieldEngineering.
  ///
  /// In ar, this message translates to:
  /// **'الهندسة'**
  String get fieldEngineering;

  /// No description provided for @fieldHealth.
  ///
  /// In ar, this message translates to:
  /// **'الصحة'**
  String get fieldHealth;

  /// No description provided for @fieldHumanities.
  ///
  /// In ar, this message translates to:
  /// **'العلوم الإنسانية'**
  String get fieldHumanities;

  /// No description provided for @fieldLaw.
  ///
  /// In ar, this message translates to:
  /// **'القانون'**
  String get fieldLaw;

  /// No description provided for @fieldScience.
  ///
  /// In ar, this message translates to:
  /// **'العلوم'**
  String get fieldScience;

  /// No description provided for @fieldTechnology.
  ///
  /// In ar, this message translates to:
  /// **'التكنولوجيا'**
  String get fieldTechnology;

  /// No description provided for @fileTooBig.
  ///
  /// In ar, this message translates to:
  /// **'حجم الملف أكبر من 10 ميغابايت. اختر ملفاً أصغر.'**
  String get fileTooBig;

  /// No description provided for @fileTypes.
  ///
  /// In ar, this message translates to:
  /// **'يمكن إرفاق PDF أو صورة فقط (JPG أو PNG أو WebP).'**
  String get fileTypes;

  /// No description provided for @filters.
  ///
  /// In ar, this message translates to:
  /// **'تصفية'**
  String get filters;

  /// No description provided for @floor.
  ///
  /// In ar, this message translates to:
  /// **'الطابق {floor}'**
  String floor(String floor);

  /// No description provided for @formActivity.
  ///
  /// In ar, this message translates to:
  /// **'اسم النشاط'**
  String get formActivity;

  /// No description provided for @formClub.
  ///
  /// In ar, this message translates to:
  /// **'النادي'**
  String get formClub;

  /// No description provided for @formDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get formDate;

  /// No description provided for @formFaculty.
  ///
  /// In ar, this message translates to:
  /// **'الكلية المنظّمة'**
  String get formFaculty;

  /// No description provided for @formFinishedBody.
  ///
  /// In ar, this message translates to:
  /// **'إذا أرسلت نموذج النادي، تظهر الفعالية في قائمة فعالياتك وتصلك تذكيراتها.'**
  String get formFinishedBody;

  /// No description provided for @formFinishedTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل اكتمل التسجيل؟'**
  String get formFinishedTitle;

  /// No description provided for @formLink.
  ///
  /// In ar, this message translates to:
  /// **'رابط نموذج Google'**
  String get formLink;

  /// No description provided for @formReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الغياب'**
  String get formReason;

  /// No description provided for @formSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'سُلّم النموذج'**
  String get formSubmitted;

  /// No description provided for @formSubmittedNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة شخصية لك فقط.'**
  String get formSubmittedNote;

  /// No description provided for @formTime.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get formTime;

  /// No description provided for @forYou.
  ///
  /// In ar, this message translates to:
  /// **'حسب اهتماماتي'**
  String get forYou;

  /// No description provided for @free.
  ///
  /// In ar, this message translates to:
  /// **'مجانية'**
  String get free;

  /// No description provided for @full.
  ///
  /// In ar, this message translates to:
  /// **'ممتلئة'**
  String get full;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @fullNameHelp.
  ///
  /// In ar, this message translates to:
  /// **'كما تكتبه على النماذج الورقية.'**
  String get fullNameHelp;

  /// No description provided for @getDirections.
  ///
  /// In ar, this message translates to:
  /// **'الاتجاهات إلى المكان'**
  String get getDirections;

  /// No description provided for @googleFormBody.
  ///
  /// In ar, this message translates to:
  /// **'سيفتح نموذج النادي على {host}. بعد إرساله، ارجع إلى التطبيق لإضافة الفعالية إلى قائمتك.'**
  String googleFormBody(String host);

  /// No description provided for @googleFormNote.
  ///
  /// In ar, this message translates to:
  /// **'يدير النادي التسجيل والمقاعد من خلال نموذج Google.'**
  String get googleFormNote;

  /// No description provided for @googleFormTitle.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل من خلال نموذج Google'**
  String get googleFormTitle;

  /// No description provided for @halls.
  ///
  /// In ar, this message translates to:
  /// **'القاعات'**
  String get halls;

  /// No description provided for @happeningNow.
  ///
  /// In ar, this message translates to:
  /// **'تحدث الآن'**
  String get happeningNow;

  /// No description provided for @hasBooth.
  ///
  /// In ar, this message translates to:
  /// **'للفعالية ركن مؤقت'**
  String get hasBooth;

  /// No description provided for @hasBoothHelp.
  ///
  /// In ar, this message translates to:
  /// **'حدّد مكانه على الخريطة.'**
  String get hasBoothHelp;

  /// No description provided for @howToFind.
  ///
  /// In ar, this message translates to:
  /// **'كيفية الوصول إلى المكان'**
  String get howToFind;

  /// No description provided for @httpsNeeded.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رابطاً كاملاً يبدأ بـ {start}'**
  String httpsNeeded(String start);

  /// No description provided for @imageTypes.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة PNG أو JPG أو WebP.'**
  String get imageTypes;

  /// No description provided for @inactive.
  ///
  /// In ar, this message translates to:
  /// **'غير فعّال'**
  String get inactive;

  /// No description provided for @inbox.
  ///
  /// In ar, this message translates to:
  /// **'الوارد'**
  String get inbox;

  /// No description provided for @inPerson.
  ///
  /// In ar, this message translates to:
  /// **'حضورياً'**
  String get inPerson;

  /// No description provided for @interests.
  ///
  /// In ar, this message translates to:
  /// **'الاهتمامات'**
  String get interests;

  /// No description provided for @interestsHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختياري. تساعد في عرض الفعاليات المناسبة.'**
  String get interestsHelp;

  /// No description provided for @isOnline.
  ///
  /// In ar, this message translates to:
  /// **'الفعالية عبر الإنترنت'**
  String get isOnline;

  /// No description provided for @joinWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'الانضمام إلى قائمة الانتظار'**
  String get joinWaitlist;

  /// No description provided for @keepListing.
  ///
  /// In ar, this message translates to:
  /// **'إبقاء الفعالية'**
  String get keepListing;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @leaveWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة قائمة الانتظار'**
  String get leaveWaitlist;

  /// No description provided for @leaveWaitlistTitle.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة قائمة الانتظار؟'**
  String get leaveWaitlistTitle;

  /// No description provided for @licenses.
  ///
  /// In ar, this message translates to:
  /// **'تراخيص البرمجيات'**
  String get licenses;

  /// No description provided for @link.
  ///
  /// In ar, this message translates to:
  /// **'رابط'**
  String get link;

  /// No description provided for @linkFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الرابط'**
  String get linkFailed;

  /// No description provided for @listingRemoved.
  ///
  /// In ar, this message translates to:
  /// **'أُزيلت الفعالية'**
  String get listingRemoved;

  /// No description provided for @liveCheckIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الحضور المباشر'**
  String get liveCheckIn;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل'**
  String get loading;

  /// No description provided for @locationDenied.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن عرض موقعك. اسمح بالموقع من إعدادات الهاتف.'**
  String get locationDenied;

  /// No description provided for @locationNeededBody.
  ///
  /// In ar, this message translates to:
  /// **'تتحقق هذه الفعالية من قربك من المكان. يُستخدم موقعك مرة واحدة الآن، ولا يُحفظ.'**
  String get locationNeededBody;

  /// No description provided for @locationNeededTitle.
  ///
  /// In ar, this message translates to:
  /// **'يلزم الموقع لتسجيل الحضور'**
  String get locationNeededTitle;

  /// No description provided for @loginLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو الرقم الجامعي'**
  String get loginLabel;

  /// No description provided for @logoTooBig.
  ///
  /// In ar, this message translates to:
  /// **'حجم الشعار أكبر من 2 ميغابايت. اختر صورة أصغر.'**
  String get logoTooBig;

  /// No description provided for @manageEvent.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الفعالية'**
  String get manageEvent;

  /// No description provided for @manualCheckIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل يدوياً'**
  String get manualCheckIn;

  /// No description provided for @manualCheckInTag.
  ///
  /// In ar, this message translates to:
  /// **'حضور مسجّل يدوياً'**
  String get manualCheckInTag;

  /// No description provided for @manualNote.
  ///
  /// In ar, this message translates to:
  /// **'للطالب الذي لا تعمل كاميرته أو اتصاله.'**
  String get manualNote;

  /// No description provided for @manualReasonHelp.
  ///
  /// In ar, this message translates to:
  /// **'يُحفظ السبب مع اسم من سجّل الحضور.'**
  String get manualReasonHelp;

  /// No description provided for @mapCredit.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الخريطة: {credit}'**
  String mapCredit(String credit);

  /// No description provided for @markAllRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل كمقروء'**
  String get markAllRead;

  /// No description provided for @markSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'سُلّم النموذج الورقي'**
  String get markSubmitted;

  /// No description provided for @message.
  ///
  /// In ar, this message translates to:
  /// **'رسالة'**
  String get message;

  /// No description provided for @messageHelp.
  ///
  /// In ar, this message translates to:
  /// **'إشعار عادي للمشاركين.'**
  String get messageHelp;

  /// No description provided for @meters.
  ///
  /// In ar, this message translates to:
  /// **'{n} متر'**
  String meters(int n);

  /// No description provided for @movePin.
  ///
  /// In ar, this message translates to:
  /// **'تغيير موقع الركن'**
  String get movePin;

  /// No description provided for @mute.
  ///
  /// In ar, this message translates to:
  /// **'كتم القناة'**
  String get mute;

  /// No description provided for @mutedNote.
  ///
  /// In ar, this message translates to:
  /// **'كُتمت الرسائل. تصل التنبيهات المهمة دائماً.'**
  String get mutedNote;

  /// No description provided for @myActivities.
  ///
  /// In ar, this message translates to:
  /// **'سجل الأنشطة'**
  String get myActivities;

  /// No description provided for @nameAr.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالعربية'**
  String get nameAr;

  /// No description provided for @nameEn.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالإنجليزية'**
  String get nameEn;

  /// No description provided for @nameRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم الكامل'**
  String get nameRequired;

  /// No description provided for @newLabel.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get newLabel;

  /// No description provided for @newPost.
  ///
  /// In ar, this message translates to:
  /// **'منشور جديد'**
  String get newPost;

  /// No description provided for @nextSteps.
  ///
  /// In ar, this message translates to:
  /// **'الخطوات التالية'**
  String get nextSteps;

  /// No description provided for @noActivities.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أنشطة بعد'**
  String get noActivities;

  /// No description provided for @noActivitiesBody.
  ///
  /// In ar, this message translates to:
  /// **'بعد تسجيل حضورك في فعالية، تُحفظ بياناتها هنا.'**
  String get noActivitiesBody;

  /// No description provided for @noClubEvents.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فعاليات بعد'**
  String get noClubEvents;

  /// No description provided for @noClubEventsBody.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ أول فعالية وأرسلها للموافقة.'**
  String get noClubEventsBody;

  /// No description provided for @noClubs.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أندية'**
  String get noClubs;

  /// No description provided for @noEvents.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فعاليات قادمة'**
  String get noEvents;

  /// No description provided for @noEventsBody.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الفعاليات هنا بعد أن تنشرها الأندية.'**
  String get noEventsBody;

  /// No description provided for @noLectures.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد محاضرات بعد'**
  String get noLectures;

  /// No description provided for @noLecturesBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف كل محاضرة تتعارض مع وقت الفعالية.'**
  String get noLecturesBody;

  /// No description provided for @noMapsApp.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد تطبيق خرائط'**
  String get noMapsApp;

  /// No description provided for @noMapsAppBody.
  ///
  /// In ar, this message translates to:
  /// **'ثبّت تطبيق خرائط، أو استخدم هذا الموقع: {point}'**
  String noMapsAppBody(String point);

  /// No description provided for @none.
  ///
  /// In ar, this message translates to:
  /// **'بدون'**
  String get none;

  /// No description provided for @noNotifications.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات'**
  String get noNotifications;

  /// No description provided for @noNotificationsBody.
  ///
  /// In ar, this message translates to:
  /// **'تظهر هنا التذكيرات وتغييرات فعالياتك.'**
  String get noNotificationsBody;

  /// No description provided for @noOutside.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فعاليات خارج الجامعة حالياً'**
  String get noOutside;

  /// No description provided for @noOutsideBody.
  ///
  /// In ar, this message translates to:
  /// **'تضيف الإدارة هنا المسابقات والورش والمؤتمرات.'**
  String get noOutsideBody;

  /// No description provided for @noPast.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فعاليات سابقة'**
  String get noPast;

  /// No description provided for @noPlaceYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحدَّد المكان بعد'**
  String get noPlaceYet;

  /// No description provided for @noPosts.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد رسائل بعد'**
  String get noPosts;

  /// No description provided for @noPostsOrganizer.
  ///
  /// In ar, this message translates to:
  /// **'أرسل أول رسالة إلى المسجّلين.'**
  String get noPostsOrganizer;

  /// No description provided for @noPostsStudent.
  ///
  /// In ar, this message translates to:
  /// **'تظهر هنا رسائل المنظّمين وتنبيهاتهم.'**
  String get noPostsStudent;

  /// No description provided for @noRegistrations.
  ///
  /// In ar, this message translates to:
  /// **'لم يسجّل أحد بعد'**
  String get noRegistrations;

  /// No description provided for @noResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get noResults;

  /// No description provided for @noResultsBody.
  ///
  /// In ar, this message translates to:
  /// **'جرّب كلمة أخرى أو تصفية أقل.'**
  String get noResultsBody;

  /// No description provided for @noSeatLimit.
  ///
  /// In ar, this message translates to:
  /// **'عدد المقاعد غير محدود'**
  String get noSeatLimit;

  /// No description provided for @noSteps.
  ///
  /// In ar, this message translates to:
  /// **'لم تُكتب خطوات الوصول إلى هذه القاعة بعد.'**
  String get noSteps;

  /// No description provided for @notAssigned.
  ///
  /// In ar, this message translates to:
  /// **'غير معيّن'**
  String get notAssigned;

  /// No description provided for @notAvailable.
  ///
  /// In ar, this message translates to:
  /// **'غير متوفر'**
  String get notAvailable;

  /// No description provided for @nothingWaiting.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات'**
  String get nothingWaiting;

  /// No description provided for @nothingWaitingBody.
  ///
  /// In ar, this message translates to:
  /// **'تظهر هنا فعاليات الأندية واقتراحاتها.'**
  String get nothingWaitingBody;

  /// No description provided for @notificationSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الإشعارات'**
  String get notificationSettings;

  /// No description provided for @notificationsOff.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات متوقفة. يمكن تفعيلها من إعدادات الهاتف.'**
  String get notificationsOff;

  /// No description provided for @notificationsOn.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل الإشعارات'**
  String get notificationsOn;

  /// No description provided for @notNow.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get notNow;

  /// No description provided for @notOnForm.
  ///
  /// In ar, this message translates to:
  /// **'المكان. غير مطلوب في النموذج الورقي.'**
  String get notOnForm;

  /// No description provided for @notSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسلَّم النموذج الورقي'**
  String get notSubmitted;

  /// No description provided for @notSubmittedCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{} one{نشاط واحد لم يُسلَّم نموذجه الورقي} two{نشاطان لم يُسلَّم نموذجاهما الورقيان} few{{n} أنشطة لم تُسلَّم نماذجها الورقية} many{{n} نشاطاً لم يُسلَّم نموذجه الورقي} other{{n} نشاط لم يُسلَّم نموذجه الورقي}}'**
  String notSubmittedCount(int n);

  /// No description provided for @notYet.
  ///
  /// In ar, this message translates to:
  /// **'ليس بعد'**
  String get notYet;

  /// No description provided for @noUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فعاليات قادمة'**
  String get noUpcoming;

  /// No description provided for @noUpcomingBody.
  ///
  /// In ar, this message translates to:
  /// **'تظهر هنا الفعاليات بعد التسجيل فيها.'**
  String get noUpcomingBody;

  /// No description provided for @noWaitlisted.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فعاليات في الانتظار'**
  String get noWaitlisted;

  /// No description provided for @numberFromEmail.
  ///
  /// In ar, this message translates to:
  /// **'مأخوذ من بريد الجامعة، ولا يمكن تغييره.'**
  String get numberFromEmail;

  /// No description provided for @numberNeeded.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقماً صحيحاً'**
  String get numberNeeded;

  /// No description provided for @ofCapacity.
  ///
  /// In ar, this message translates to:
  /// **'من {n, plural, one{مقعد واحد} two{مقعدين} few{{n} مقاعد} many{{n} مقعداً} other{{n} مقعد}}'**
  String ofCapacity(int n);

  /// No description provided for @officialSite.
  ///
  /// In ar, this message translates to:
  /// **'الموقع الرسمي'**
  String get officialSite;

  /// No description provided for @officialSiteHelp.
  ///
  /// In ar, this message translates to:
  /// **'رابط الجهة المنظّمة نفسها، ويبدأ بـ {start}'**
  String officialSiteHelp(String start);

  /// No description provided for @offlineBanner.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال. تُعرض آخر بيانات محفوظة.'**
  String get offlineBanner;

  /// No description provided for @offlineTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال'**
  String get offlineTitle;

  /// No description provided for @onboardingTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الحساب'**
  String get onboardingTitle;

  /// No description provided for @onCampus.
  ///
  /// In ar, this message translates to:
  /// **'داخل الجامعة'**
  String get onCampus;

  /// No description provided for @online.
  ///
  /// In ar, this message translates to:
  /// **'عبر الإنترنت'**
  String get online;

  /// No description provided for @onWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'اسمك في قائمة الانتظار. سيصلك إشعار عند توفر مقعد.'**
  String get onWaitlist;

  /// No description provided for @openForm.
  ///
  /// In ar, this message translates to:
  /// **'فتح النموذج'**
  String get openForm;

  /// No description provided for @openOfficialSite.
  ///
  /// In ar, this message translates to:
  /// **'فتح الموقع الرسمي'**
  String get openOfficialSite;

  /// No description provided for @openSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get openSettings;

  /// No description provided for @openSite.
  ///
  /// In ar, this message translates to:
  /// **'فتح الموقع'**
  String get openSite;

  /// No description provided for @openSiteBody.
  ///
  /// In ar, this message translates to:
  /// **'سيفتح الموقع {host} في المتصفح. لا تديره الجامعة ولا هذا التطبيق.'**
  String openSiteBody(String host);

  /// No description provided for @openSiteTitle.
  ///
  /// In ar, this message translates to:
  /// **'الانتقال إلى موقع خارجي'**
  String get openSiteTitle;

  /// No description provided for @optionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'{label} (اختياري)'**
  String optionalLabel(String label);

  /// No description provided for @organizer.
  ///
  /// In ar, this message translates to:
  /// **'الجهة المنظّمة'**
  String get organizer;

  /// No description provided for @outsideAsu.
  ///
  /// In ar, this message translates to:
  /// **'خارج الجامعة'**
  String get outsideAsu;

  /// No description provided for @outsideNote.
  ///
  /// In ar, this message translates to:
  /// **'تُنظَّم هذه الفعالية خارج الجامعة، ولا تدير الجامعة التسجيل فيها.'**
  String get outsideNote;

  /// No description provided for @outsideSuggestions.
  ///
  /// In ar, this message translates to:
  /// **'اقتراحات من خارج الجامعة'**
  String get outsideSuggestions;

  /// No description provided for @partFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل جزء من الصفحة. اسحب للأسفل للتحديث.'**
  String get partFailed;

  /// No description provided for @past.
  ///
  /// In ar, this message translates to:
  /// **'السابقة'**
  String get past;

  /// No description provided for @photoOf.
  ///
  /// In ar, this message translates to:
  /// **'صورة {place}'**
  String photoOf(String place);

  /// No description provided for @pilotNote.
  ///
  /// In ar, this message translates to:
  /// **'مشروع طلابي، نسخة تجريبية'**
  String get pilotNote;

  /// No description provided for @pin.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت'**
  String get pin;

  /// No description provided for @pinned.
  ///
  /// In ar, this message translates to:
  /// **'مثبّت'**
  String get pinned;

  /// No description provided for @pinNeeded.
  ///
  /// In ar, this message translates to:
  /// **'حدّد موقع الركن على الخريطة'**
  String get pinNeeded;

  /// No description provided for @place.
  ///
  /// In ar, this message translates to:
  /// **'المكان'**
  String get place;

  /// No description provided for @placeUnverified.
  ///
  /// In ar, this message translates to:
  /// **'لم يُتحقَّق من هذا الموقع في الجامعة بعد، وقد لا يكون دقيقاً.'**
  String get placeUnverified;

  /// No description provided for @points.
  ///
  /// In ar, this message translates to:
  /// **'النقاط'**
  String get points;

  /// No description provided for @pointsByAdmin.
  ///
  /// In ar, this message translates to:
  /// **'يحدد مسؤول الكلية نقاط الفعالية وعذر الغياب عند الموافقة.'**
  String get pointsByAdmin;

  /// No description provided for @pointsCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{0 نقطة} one{نقطة واحدة} two{نقطتان} few{{n} نقاط} many{{n} نقطة} other{{n} نقطة}}'**
  String pointsCount(int n);

  /// No description provided for @pointsHelp.
  ///
  /// In ar, this message translates to:
  /// **'من 0 إلى 100. لا يمكن تعديلها بعد بدء تسجيل الحضور.'**
  String get pointsHelp;

  /// No description provided for @pointsLockNote.
  ///
  /// In ar, this message translates to:
  /// **'حتى بدء تسجيل الحضور'**
  String get pointsLockNote;

  /// No description provided for @pointsNotSet.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحدَّد النقاط بعد'**
  String get pointsNotSet;

  /// No description provided for @pointsRange.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقماً من 0 إلى 100'**
  String get pointsRange;

  /// No description provided for @pointsRecordedNote.
  ///
  /// In ar, this message translates to:
  /// **'تُسجَّل في التطبيق بعد الحضور'**
  String get pointsRecordedNote;

  /// No description provided for @pointsReversed.
  ///
  /// In ar, this message translates to:
  /// **'سُحبت النقاط'**
  String get pointsReversed;

  /// No description provided for @pointsReversedDone.
  ///
  /// In ar, this message translates to:
  /// **'سُحبت النقاط وحُفظ السبب'**
  String get pointsReversedDone;

  /// No description provided for @posted.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل المنشور'**
  String get posted;

  /// No description provided for @postOptions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات المنشور'**
  String get postOptions;

  /// No description provided for @postText.
  ///
  /// In ar, this message translates to:
  /// **'نص المنشور'**
  String get postText;

  /// No description provided for @president.
  ///
  /// In ar, this message translates to:
  /// **'رئيس النادي'**
  String get president;

  /// No description provided for @printPdf.
  ///
  /// In ar, this message translates to:
  /// **'طباعة PDF'**
  String get printPdf;

  /// No description provided for @privacyPolicy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacyPolicy;

  /// No description provided for @publish.
  ///
  /// In ar, this message translates to:
  /// **'نشر'**
  String get publish;

  /// No description provided for @publishedEditNote.
  ///
  /// In ar, this message translates to:
  /// **'الفعالية منشورة. يمكن تغيير الوقت والمكان والوصف والمقاعد، ويصل تنبيه إلى المسجّلين عند تغيير الوقت أو المكان.'**
  String get publishedEditNote;

  /// No description provided for @qrChanges.
  ///
  /// In ar, this message translates to:
  /// **'يتغيّر الرمز كل 30 ثانية، فلا تفيد صورته لاحقاً.'**
  String get qrChanges;

  /// No description provided for @qrLabel.
  ///
  /// In ar, this message translates to:
  /// **'رمز تسجيل الحضور. يمسحه الطلبة من التطبيق.'**
  String get qrLabel;

  /// No description provided for @readOnlyChannel.
  ///
  /// In ar, this message translates to:
  /// **'يكتب المنظّمون فقط في هذه القناة.'**
  String get readOnlyChannel;

  /// No description provided for @reason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get reason;

  /// No description provided for @reasonGiven.
  ///
  /// In ar, this message translates to:
  /// **'السبب: {reason}'**
  String reasonGiven(String reason);

  /// No description provided for @recordedInApp.
  ///
  /// In ar, this message translates to:
  /// **'مسجّلة في التطبيق'**
  String get recordedInApp;

  /// No description provided for @recordedInAppNote.
  ///
  /// In ar, this message translates to:
  /// **'هذه النقاط مسجّلة في التطبيق فقط. تُحتسب في الجامعة بعد تسليم النموذج الورقي وقبوله.'**
  String get recordedInAppNote;

  /// No description provided for @register.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل في الفعالية'**
  String get register;

  /// No description provided for @registered.
  ///
  /// In ar, this message translates to:
  /// **'مسجّل'**
  String get registered;

  /// No description provided for @registeredCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{لا يوجد مسجّلون} one{مسجّل واحد} two{مسجّلان} few{{n} مسجّلين} many{{n} مسجّلاً} other{{n} مسجّل}}'**
  String registeredCount(int n);

  /// No description provided for @registerOnSite.
  ///
  /// In ar, this message translates to:
  /// **'يتم التسجيل في موقع الجهة المنظّمة.'**
  String get registerOnSite;

  /// No description provided for @registration.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل'**
  String get registration;

  /// No description provided for @registrationCancelled.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي التسجيل'**
  String get registrationCancelled;

  /// No description provided for @registrationClosed.
  ///
  /// In ar, this message translates to:
  /// **'انتهى التسجيل'**
  String get registrationClosed;

  /// No description provided for @registrationsAndAttendance.
  ///
  /// In ar, this message translates to:
  /// **'المسجّلون والحضور'**
  String get registrationsAndAttendance;

  /// No description provided for @reject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get reject;

  /// No description provided for @rejectedBecause.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض: {reason}'**
  String rejectedBecause(String reason);

  /// No description provided for @rejectHelp.
  ///
  /// In ar, this message translates to:
  /// **'يصل السبب إلى النادي.'**
  String get rejectHelp;

  /// No description provided for @rejectTitle.
  ///
  /// In ar, this message translates to:
  /// **'رفض الطلب'**
  String get rejectTitle;

  /// No description provided for @reminders.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات'**
  String get reminders;

  /// No description provided for @remindersHelp.
  ///
  /// In ar, this message translates to:
  /// **'قبل الفعالية بيوم وبساعة.'**
  String get remindersHelp;

  /// No description provided for @remove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get remove;

  /// No description provided for @removeAdmin.
  ///
  /// In ar, this message translates to:
  /// **'إزالة المسؤول'**
  String get removeAdmin;

  /// No description provided for @removedFromSaved.
  ///
  /// In ar, this message translates to:
  /// **'أُزيلت من المحفوظات'**
  String get removedFromSaved;

  /// No description provided for @removeFile.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الملف'**
  String get removeFile;

  /// No description provided for @removeLeaderBody.
  ///
  /// In ar, this message translates to:
  /// **'سيفقد صلاحية إدارة النادي فوراً.'**
  String get removeLeaderBody;

  /// No description provided for @removeLeaderTitle.
  ///
  /// In ar, this message translates to:
  /// **'إزالة {name}؟'**
  String removeLeaderTitle(String name);

  /// No description provided for @removeListing.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الفعالية'**
  String get removeListing;

  /// No description provided for @removeListingTitle.
  ///
  /// In ar, this message translates to:
  /// **'إزالة هذه الفعالية من التطبيق؟'**
  String get removeListingTitle;

  /// No description provided for @removeRole.
  ///
  /// In ar, this message translates to:
  /// **'إزالة {role}'**
  String removeRole(String role);

  /// No description provided for @removeStaff.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الموظف'**
  String get removeStaff;

  /// No description provided for @removeStaffBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف حسابه وصلاحياته، ولن يستطيع الدخول.'**
  String get removeStaffBody;

  /// No description provided for @reportClosed.
  ///
  /// In ar, this message translates to:
  /// **'أُغلق البلاغ'**
  String get reportClosed;

  /// No description provided for @reportedBecause.
  ///
  /// In ar, this message translates to:
  /// **'بلاغ: {reason}'**
  String reportedBecause(String reason);

  /// No description provided for @reportHelp.
  ///
  /// In ar, this message translates to:
  /// **'مثال: الرابط لا يعمل، أو الجهة غير معروفة.'**
  String get reportHelp;

  /// No description provided for @reportListing.
  ///
  /// In ar, this message translates to:
  /// **'الإبلاغ عن هذه الفعالية'**
  String get reportListing;

  /// No description provided for @reportReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب البلاغ'**
  String get reportReason;

  /// No description provided for @reports.
  ///
  /// In ar, this message translates to:
  /// **'البلاغات'**
  String get reports;

  /// No description provided for @reportSent.
  ///
  /// In ar, this message translates to:
  /// **'وصل البلاغ إلى الإدارة. شكراً لك.'**
  String get reportSent;

  /// No description provided for @reportTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإبلاغ عن الفعالية'**
  String get reportTitle;

  /// No description provided for @requiredField.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get requiredField;

  /// No description provided for @resendCode.
  ///
  /// In ar, this message translates to:
  /// **'إرسال رمز جديد'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In ar, this message translates to:
  /// **'رمز جديد بعد {n} ث'**
  String resendIn(int n);

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @reversedBecause.
  ///
  /// In ar, this message translates to:
  /// **'سُحبت النقاط. السبب: {reason}'**
  String reversedBecause(String reason);

  /// No description provided for @reversePoints.
  ///
  /// In ar, this message translates to:
  /// **'سحب النقاط'**
  String get reversePoints;

  /// No description provided for @reversePointsTitle.
  ///
  /// In ar, this message translates to:
  /// **'سحب نقاط {name}'**
  String reversePointsTitle(String name);

  /// No description provided for @review.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get review;

  /// No description provided for @rosterPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الأسماء والأرقام الجامعية للمنظّمين والإدارة فقط.'**
  String get rosterPrivacy;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التغييرات'**
  String get saveChanges;

  /// No description provided for @saved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ'**
  String get saved;

  /// No description provided for @savedOutside.
  ///
  /// In ar, this message translates to:
  /// **'محفوظة من خارج الجامعة'**
  String get savedOutside;

  /// No description provided for @saveDraft.
  ///
  /// In ar, this message translates to:
  /// **'حفظ كمسودة'**
  String get saveDraft;

  /// No description provided for @savedWithReminder.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت. سنذكّرك قبل انتهاء التسجيل وقبل الفعالية.'**
  String get savedWithReminder;

  /// No description provided for @scanAgain.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المسح'**
  String get scanAgain;

  /// No description provided for @scanCode.
  ///
  /// In ar, this message translates to:
  /// **'مسح رمز الحضور'**
  String get scanCode;

  /// No description provided for @scanHelp.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا نحو الرمز الظاهر على شاشة المنظّم.'**
  String get scanHelp;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن فعالية أو نادٍ'**
  String get searchHint;

  /// No description provided for @seatCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, one{مقعد واحد} two{مقعدان} few{{n} مقاعد} many{{n} مقعداً} other{{n} مقعد}}'**
  String seatCount(int n);

  /// No description provided for @seats.
  ///
  /// In ar, this message translates to:
  /// **'عدد المقاعد'**
  String get seats;

  /// No description provided for @seatsByClub.
  ///
  /// In ar, this message translates to:
  /// **'يدير النادي المقاعد في نموذج Google'**
  String get seatsByClub;

  /// No description provided for @seatsHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتركه فارغاً إذا كان العدد غير محدود.'**
  String get seatsHelp;

  /// No description provided for @seatsLeft.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{لا توجد مقاعد متاحة} one{بقي مقعد واحد} two{بقي مقعدان} few{بقيت {n} مقاعد} many{بقي {n} مقعداً} other{بقي {n} مقعد}}'**
  String seatsLeft(int n);

  /// No description provided for @sendAlert.
  ///
  /// In ar, this message translates to:
  /// **'إرسال التنبيه'**
  String get sendAlert;

  /// No description provided for @sendCode.
  ///
  /// In ar, this message translates to:
  /// **'إرسال رمز الدخول'**
  String get sendCode;

  /// No description provided for @sendMessage.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرسالة'**
  String get sendMessage;

  /// No description provided for @sendReport.
  ///
  /// In ar, this message translates to:
  /// **'إرسال البلاغ'**
  String get sendReport;

  /// No description provided for @sendSuggestion.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الاقتراح'**
  String get sendSuggestion;

  /// No description provided for @sentForApproval.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت الفعالية للموافقة'**
  String get sentForApproval;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @showMyPosition.
  ///
  /// In ar, this message translates to:
  /// **'عرض موقعي'**
  String get showMyPosition;

  /// No description provided for @showOnMap.
  ///
  /// In ar, this message translates to:
  /// **'عرض على الخريطة'**
  String get showOnMap;

  /// No description provided for @showResults.
  ///
  /// In ar, this message translates to:
  /// **'عرض النتائج'**
  String get showResults;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get signIn;

  /// No description provided for @signInBody.
  ///
  /// In ar, this message translates to:
  /// **'لا حاجة إلى كلمة مرور. يصلك رمز على بريد الجامعة.'**
  String get signInBody;

  /// No description provided for @signInTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get signInTitle;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get signOutTitle;

  /// No description provided for @signPaperToo.
  ///
  /// In ar, this message translates to:
  /// **'لا يغني ذلك عن التوقيع على كشف الحضور الورقي إذا طلبه المنظّم.'**
  String get signPaperToo;

  /// No description provided for @staffEmail.
  ///
  /// In ar, this message translates to:
  /// **'بريد الموظف'**
  String get staffEmail;

  /// No description provided for @staffSignIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول الموظفين'**
  String get staffSignIn;

  /// No description provided for @staffWhoCanSignIn.
  ///
  /// In ar, this message translates to:
  /// **'الموظفون المسموح لهم بالدخول'**
  String get staffWhoCanSignIn;

  /// No description provided for @start.
  ///
  /// In ar, this message translates to:
  /// **'بدء الاستخدام'**
  String get start;

  /// No description provided for @starts.
  ///
  /// In ar, this message translates to:
  /// **'البداية'**
  String get starts;

  /// No description provided for @statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get statusCancelled;

  /// No description provided for @statusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'منتهية'**
  String get statusCompleted;

  /// No description provided for @statusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get statusDraft;

  /// No description provided for @statusPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الموافقة'**
  String get statusPending;

  /// No description provided for @statusPublished.
  ///
  /// In ar, this message translates to:
  /// **'منشورة'**
  String get statusPublished;

  /// No description provided for @statusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة'**
  String get statusRejected;

  /// No description provided for @studentCheckedIn.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل حضور الطالب'**
  String get studentCheckedIn;

  /// No description provided for @studentNumber.
  ///
  /// In ar, this message translates to:
  /// **'الرقم الجامعي'**
  String get studentNumber;

  /// No description provided for @studentNumberInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرقم الجامعي بالأرقام فقط'**
  String get studentNumberInvalid;

  /// No description provided for @studentSignIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول الطلبة'**
  String get studentSignIn;

  /// No description provided for @submitForApproval.
  ///
  /// In ar, this message translates to:
  /// **'إرسال للموافقة'**
  String get submitForApproval;

  /// No description provided for @submittedNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة شخصية لتتبّع ما سلّمته. لا تصل إلى الجامعة.'**
  String get submittedNote;

  /// No description provided for @submittedOnPaper.
  ///
  /// In ar, this message translates to:
  /// **'سُلّم النموذج الورقي'**
  String get submittedOnPaper;

  /// No description provided for @suggestionSent.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل الاقتراح للموافقة'**
  String get suggestionSent;

  /// No description provided for @suggestNote.
  ///
  /// In ar, this message translates to:
  /// **'يراجع مسؤول الكلية الاقتراح قبل أن يظهر للطلبة.'**
  String get suggestNote;

  /// No description provided for @suggestOutside.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح فعالية خارج الجامعة'**
  String get suggestOutside;

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabMap.
  ///
  /// In ar, this message translates to:
  /// **'الخريطة'**
  String get tabMap;

  /// No description provided for @tabMyEvents.
  ///
  /// In ar, this message translates to:
  /// **'فعالياتي'**
  String get tabMyEvents;

  /// No description provided for @teamSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم الفريق'**
  String get teamSize;

  /// No description provided for @titleAr.
  ///
  /// In ar, this message translates to:
  /// **'العنوان بالعربية'**
  String get titleAr;

  /// No description provided for @titleEn.
  ///
  /// In ar, this message translates to:
  /// **'العنوان بالإنجليزية'**
  String get titleEn;

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get today;

  /// No description provided for @type.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get type;

  /// No description provided for @typeCompetition.
  ///
  /// In ar, this message translates to:
  /// **'مسابقة'**
  String get typeCompetition;

  /// No description provided for @typeConference.
  ///
  /// In ar, this message translates to:
  /// **'مؤتمر'**
  String get typeConference;

  /// No description provided for @typeCultural.
  ///
  /// In ar, this message translates to:
  /// **'ثقافية'**
  String get typeCultural;

  /// No description provided for @typeExhibition.
  ///
  /// In ar, this message translates to:
  /// **'معرض'**
  String get typeExhibition;

  /// No description provided for @typeHackathon.
  ///
  /// In ar, this message translates to:
  /// **'هاكاثون'**
  String get typeHackathon;

  /// No description provided for @typeLecture.
  ///
  /// In ar, this message translates to:
  /// **'محاضرة'**
  String get typeLecture;

  /// No description provided for @typeOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get typeOther;

  /// No description provided for @typeSports.
  ///
  /// In ar, this message translates to:
  /// **'رياضية'**
  String get typeSports;

  /// No description provided for @typeVolunteering.
  ///
  /// In ar, this message translates to:
  /// **'تطوع'**
  String get typeVolunteering;

  /// No description provided for @typeWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'ورشة عمل'**
  String get typeWorkshop;

  /// No description provided for @undoSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'تراجع عن التسليم'**
  String get undoSubmitted;

  /// No description provided for @universityLogo.
  ///
  /// In ar, this message translates to:
  /// **'شعار الجامعة'**
  String get universityLogo;

  /// No description provided for @universityWide.
  ///
  /// In ar, this message translates to:
  /// **'على مستوى الجامعة'**
  String get universityWide;

  /// No description provided for @unmute.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الكتم'**
  String get unmute;

  /// No description provided for @unmuted.
  ///
  /// In ar, this message translates to:
  /// **'عادت رسائل القناة'**
  String get unmuted;

  /// No description provided for @unpin.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التثبيت'**
  String get unpin;

  /// No description provided for @unreadCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{لا جديد} one{رسالة جديدة} two{رسالتان جديدتان} few{{n} رسائل جديدة} many{{n} رسالة جديدة} other{{n} رسالة جديدة}}'**
  String unreadCount(int n);

  /// No description provided for @unsave.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من المحفوظات'**
  String get unsave;

  /// No description provided for @upcoming.
  ///
  /// In ar, this message translates to:
  /// **'القادمة'**
  String get upcoming;

  /// No description provided for @useGoogleForm.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل من خلال نموذج Google'**
  String get useGoogleForm;

  /// No description provided for @useGoogleFormHelp.
  ///
  /// In ar, this message translates to:
  /// **'لا يدير التطبيق المقاعد في هذه الحالة.'**
  String get useGoogleFormHelp;

  /// No description provided for @usePin.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد الموقع'**
  String get usePin;

  /// No description provided for @viewAsStudent.
  ///
  /// In ar, this message translates to:
  /// **'عرض كما يراها الطالب'**
  String get viewAsStudent;

  /// No description provided for @waitingForAdmin.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار موافقة مسؤول الكلية.'**
  String get waitingForAdmin;

  /// No description provided for @waitlisted.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الانتظار'**
  String get waitlisted;

  /// No description provided for @waitlistNote.
  ///
  /// In ar, this message translates to:
  /// **'عند توفر مقعد، ينتقل إليك تلقائياً ويصلك إشعار.'**
  String get waitlistNote;

  /// No description provided for @walkIns.
  ///
  /// In ar, this message translates to:
  /// **'قبول الحضور بلا تسجيل'**
  String get walkIns;

  /// No description provided for @walkInsAllowed.
  ///
  /// In ar, this message translates to:
  /// **'يمكن الحضور بلا تسجيل'**
  String get walkInsAllowed;

  /// No description provided for @walkInsHelp.
  ///
  /// In ar, this message translates to:
  /// **'يستطيع أي طالب مسح الرمز عند الباب.'**
  String get walkInsHelp;

  /// No description provided for @whoCanJoin.
  ///
  /// In ar, this message translates to:
  /// **'من يستطيع المشاركة'**
  String get whoCanJoin;

  /// No description provided for @whyNotifications.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الإشعارات ليصلك تذكير قبل الفعالية، وتنبيه إذا تغيّر الوقت أو المكان.'**
  String get whyNotifications;

  /// No description provided for @yes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get yes;

  /// No description provided for @youAreRegistered.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيلك'**
  String get youAreRegistered;

  /// No description provided for @youAreWaitlisted.
  ///
  /// In ar, this message translates to:
  /// **'اسمك في قائمة الانتظار'**
  String get youAreWaitlisted;

  /// No description provided for @yourPosition.
  ///
  /// In ar, this message translates to:
  /// **'موقعك الحالي'**
  String get yourPosition;

  /// No description provided for @savedToMyEvents.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت في فعالياتي'**
  String get savedToMyEvents;

  /// No description provided for @changesSavedPending.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت التغييرات. ما زالت الفعالية بانتظار الموافقة.'**
  String get changesSavedPending;

  /// No description provided for @formSent.
  ///
  /// In ar, this message translates to:
  /// **'أرسلتُ النموذج'**
  String get formSent;

  /// No description provided for @editDetails.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البيانات'**
  String get editDetails;

  /// No description provided for @detailsSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت البيانات'**
  String get detailsSaved;

  /// No description provided for @cancelFormBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُزال الفعالية من قائمتك، ولن تظهر لك قناتها. لإلغاء النموذج نفسه، تواصل مع النادي.'**
  String get cancelFormBody;

  /// No description provided for @leftWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'غادرت قائمة الانتظار'**
  String get leftWaitlist;

  /// No description provided for @noInterestMatch.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فعاليات قادمة حسب اهتماماتك'**
  String get noInterestMatch;

  /// No description provided for @showAllEvents.
  ///
  /// In ar, this message translates to:
  /// **'عرض كل الفعاليات'**
  String get showAllEvents;

  /// No description provided for @workspaceStudent.
  ///
  /// In ar, this message translates to:
  /// **'طالب'**
  String get workspaceStudent;

  /// No description provided for @workspaceAdmin.
  ///
  /// In ar, this message translates to:
  /// **'الإدارة'**
  String get workspaceAdmin;

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get account;

  /// No description provided for @switchTo.
  ///
  /// In ar, this message translates to:
  /// **'التبديل إلى'**
  String get switchTo;

  /// No description provided for @appearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'مثل الهاتف'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @yourData.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك'**
  String get yourData;

  /// No description provided for @yourDataBody.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب يزيل اسمك وتسجيلاتك وسجل فعالياتك من التطبيق.'**
  String get yourDataBody;

  /// No description provided for @tabInbox.
  ///
  /// In ar, this message translates to:
  /// **'الوارد'**
  String get tabInbox;

  /// No description provided for @tabToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get tabToday;

  /// No description provided for @tabEvents.
  ///
  /// In ar, this message translates to:
  /// **'الفعاليات'**
  String get tabEvents;

  /// No description provided for @tabClub.
  ///
  /// In ar, this message translates to:
  /// **'النادي'**
  String get tabClub;

  /// No description provided for @tabReview.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة'**
  String get tabReview;

  /// No description provided for @tabClubs.
  ///
  /// In ar, this message translates to:
  /// **'الأندية'**
  String get tabClubs;

  /// No description provided for @tabPeople.
  ///
  /// In ar, this message translates to:
  /// **'الأشخاص'**
  String get tabPeople;

  /// No description provided for @hello.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً {name}'**
  String hello(String name);

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'البحث'**
  String get search;

  /// No description provided for @nextUp.
  ///
  /// In ar, this message translates to:
  /// **'التالية لك'**
  String get nextUp;

  /// No description provided for @startsSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get startsSoon;

  /// No description provided for @directions.
  ///
  /// In ar, this message translates to:
  /// **'الطريق'**
  String get directions;

  /// No description provided for @details.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get details;

  /// No description provided for @checkedInStatus.
  ///
  /// In ar, this message translates to:
  /// **'سجّلت حضورك'**
  String get checkedInStatus;

  /// No description provided for @dayEvents.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{لا فعاليات} one{فعالية واحدة} two{فعاليتان} few{{n} فعاليات} many{{n} فعالية} other{{n} فعالية}}'**
  String dayEvents(int n);

  /// No description provided for @nothingOnDay.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فعاليات أخرى في هذا اليوم'**
  String get nothingOnDay;

  /// No description provided for @laterEvents.
  ///
  /// In ar, this message translates to:
  /// **'بعد ذلك'**
  String get laterEvents;

  /// No description provided for @howToGetThere.
  ///
  /// In ar, this message translates to:
  /// **'كيف تصل؟'**
  String get howToGetThere;

  /// No description provided for @stepsWithPictures.
  ///
  /// In ar, this message translates to:
  /// **'خطوات بالصور من أقرب بوابة'**
  String get stepsWithPictures;

  /// No description provided for @mapAndGoogle.
  ///
  /// In ar, this message translates to:
  /// **'الموقع على الخريطة وخرائط Google'**
  String get mapAndGoogle;

  /// No description provided for @includesExcuse.
  ///
  /// In ar, this message translates to:
  /// **'تشمل عذر غياب عن محاضراتك'**
  String get includesExcuse;

  /// No description provided for @attendedTab.
  ///
  /// In ar, this message translates to:
  /// **'حضرتها'**
  String get attendedTab;

  /// No description provided for @notAttended.
  ///
  /// In ar, this message translates to:
  /// **'لم تحضرها'**
  String get notAttended;

  /// No description provided for @eventsAttended.
  ///
  /// In ar, this message translates to:
  /// **'الفعاليات التي حضرتها'**
  String get eventsAttended;

  /// No description provided for @pointsWord.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{نقطة} one{نقطة} two{نقطة} few{نقاط} many{نقطة} other{نقطة}}'**
  String pointsWord(int n);

  /// No description provided for @recordedFrom.
  ///
  /// In ar, this message translates to:
  /// **'مسجّلة في التطبيق من {n, plural, zero{0 فعالية} one{فعالية واحدة} two{فعاليتين} few{{n} فعاليات} many{{n} فعالية} other{{n} فعالية}}'**
  String recordedFrom(int n);

  /// No description provided for @formsLeft.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{لا نماذج متبقية} one{بقي نموذج واحد} two{بقي نموذجان} few{بقيت {n} نماذج} many{بقي {n} نموذجاً} other{بقي {n} نموذج}}'**
  String formsLeft(int n);

  /// No description provided for @formsReady.
  ///
  /// In ar, this message translates to:
  /// **'البيانات جاهزة للنسخ'**
  String get formsReady;

  /// No description provided for @begin.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get begin;

  /// No description provided for @handedIn.
  ///
  /// In ar, this message translates to:
  /// **'سُلّمت'**
  String get handedIn;

  /// No description provided for @notHandedIn.
  ///
  /// In ar, this message translates to:
  /// **'لم تُسلّم'**
  String get notHandedIn;

  /// No description provided for @paperForm.
  ///
  /// In ar, this message translates to:
  /// **'بيانات النموذج الورقي'**
  String get paperForm;

  /// No description provided for @checkedInNote.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت في فعالياتك. بعد الفعالية، انسخ بياناتها إلى نموذج النقاط الورقي.'**
  String get checkedInNote;

  /// No description provided for @showMyEvents.
  ///
  /// In ar, this message translates to:
  /// **'عرض فعالياتي'**
  String get showMyEvents;

  /// No description provided for @timeLine.
  ///
  /// In ar, this message translates to:
  /// **'الساعة {time}'**
  String timeLine(String time);

  /// No description provided for @wayTo.
  ///
  /// In ar, this message translates to:
  /// **'الطريق إلى {place}'**
  String wayTo(String place);

  /// No description provided for @walkMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{place}، نحو {n, plural, zero{0 دقيقة} one{دقيقة} two{دقيقتين} few{{n} دقائق} many{{n} دقيقة} other{{n} دقيقة}} مشياً'**
  String walkMinutes(String place, int n);

  /// No description provided for @whereFrom.
  ///
  /// In ar, this message translates to:
  /// **'من أين تبدأ؟'**
  String get whereFrom;

  /// No description provided for @fromFaculty.
  ///
  /// In ar, this message translates to:
  /// **'كليتي'**
  String get fromFaculty;

  /// No description provided for @fromParking.
  ///
  /// In ar, this message translates to:
  /// **'موقف السيارات'**
  String get fromParking;

  /// No description provided for @stepFree.
  ///
  /// In ar, this message translates to:
  /// **'طريق بلا درج'**
  String get stepFree;

  /// No description provided for @startWalking.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ المشي'**
  String get startWalking;

  /// No description provided for @googleMaps.
  ///
  /// In ar, this message translates to:
  /// **'خرائط Google'**
  String get googleMaps;

  /// No description provided for @stepOf.
  ///
  /// In ar, this message translates to:
  /// **'{i} من {n}'**
  String stepOf(int i, int n);

  /// No description provided for @nextStep.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get nextStep;

  /// No description provided for @previousStep.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get previousStep;

  /// No description provided for @closeSteps.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق الخطوات'**
  String get closeSteps;

  /// No description provided for @cantFind.
  ///
  /// In ar, this message translates to:
  /// **'لم أجد المكان'**
  String get cantFind;

  /// No description provided for @stepsUnverified.
  ///
  /// In ar, this message translates to:
  /// **'لم يُجرّب هذا الطريق في الجامعة بعد، وقد لا يكون دقيقاً.'**
  String get stepsUnverified;

  /// No description provided for @noStepsUseMap.
  ///
  /// In ar, this message translates to:
  /// **'لم تُكتب خطوات الوصول إلى هذا المكان بعد. استخدم الخريطة أو خرائط Google.'**
  String get noStepsUseMap;

  /// No description provided for @askInChannel.
  ///
  /// In ar, this message translates to:
  /// **'اسأل المنظّمين في قناة الفعالية'**
  String get askInChannel;

  /// No description provided for @mapList.
  ///
  /// In ar, this message translates to:
  /// **'عرض كقائمة'**
  String get mapList;

  /// No description provided for @mapView.
  ///
  /// In ar, this message translates to:
  /// **'عرض الخريطة'**
  String get mapView;

  /// No description provided for @places.
  ///
  /// In ar, this message translates to:
  /// **'الأماكن'**
  String get places;

  /// No description provided for @startCheckIn.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ تسجيل الحضور'**
  String get startCheckIn;

  /// No description provided for @attendanceList.
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get attendanceList;

  /// No description provided for @needsAttention.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج إلى انتباهك'**
  String get needsAttention;

  /// No description provided for @cameWord.
  ///
  /// In ar, this message translates to:
  /// **'حضروا'**
  String get cameWord;

  /// No description provided for @outOf.
  ///
  /// In ar, this message translates to:
  /// **'من {n}'**
  String outOf(int n);

  /// No description provided for @nothingNeedsYou.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء يحتاج إلى انتباهك الآن'**
  String get nothingNeedsYou;

  /// No description provided for @noEventNow.
  ///
  /// In ar, this message translates to:
  /// **'لا فعالية قادمة للنادي'**
  String get noEventNow;

  /// No description provided for @missingPlace.
  ///
  /// In ar, this message translates to:
  /// **'ينقصها المكان'**
  String get missingPlace;

  /// No description provided for @notSentYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تُرسل للموافقة بعد'**
  String get notSentYet;

  /// No description provided for @waitingReply.
  ///
  /// In ar, this message translates to:
  /// **'تنتظر رد المسؤول'**
  String get waitingReply;

  /// No description provided for @registeredWord.
  ///
  /// In ar, this message translates to:
  /// **'مسجّلون'**
  String get registeredWord;

  /// No description provided for @seatsWord.
  ///
  /// In ar, this message translates to:
  /// **'المقاعد'**
  String get seatsWord;

  /// No description provided for @attendedWord.
  ///
  /// In ar, this message translates to:
  /// **'حضروا'**
  String get attendedWord;

  /// No description provided for @unlimited.
  ///
  /// In ar, this message translates to:
  /// **'بلا حد'**
  String get unlimited;

  /// No description provided for @otherToday.
  ///
  /// In ar, this message translates to:
  /// **'فعاليات أخرى قريبة'**
  String get otherToday;

  /// No description provided for @stepWhat.
  ///
  /// In ar, this message translates to:
  /// **'ما الفعالية؟'**
  String get stepWhat;

  /// No description provided for @stepWhen.
  ///
  /// In ar, this message translates to:
  /// **'الموعد والمكان'**
  String get stepWhen;

  /// No description provided for @stepRegistration.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل'**
  String get stepRegistration;

  /// No description provided for @stepPreview.
  ///
  /// In ar, this message translates to:
  /// **'المعاينة'**
  String get stepPreview;

  /// No description provided for @previewNote.
  ///
  /// In ar, this message translates to:
  /// **'هكذا يراها الطلبة. راجعها ثم أرسلها.'**
  String get previewNote;

  /// No description provided for @continueStep.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueStep;

  /// No description provided for @draftRestored.
  ///
  /// In ar, this message translates to:
  /// **'أعدنا آخر ما كتبته.'**
  String get draftRestored;

  /// No description provided for @startOver.
  ///
  /// In ar, this message translates to:
  /// **'البدء من جديد'**
  String get startOver;

  /// No description provided for @savedOnPhone.
  ///
  /// In ar, this message translates to:
  /// **'يُحفظ ما تكتبه على هذا الهاتف تلقائياً.'**
  String get savedOnPhone;

  /// No description provided for @coverPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة الغلاف'**
  String get coverPhoto;

  /// No description provided for @coverHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختيارية. بلا صورة، نعرض رسمة حسب نوع الفعالية.'**
  String get coverHelp;

  /// No description provided for @chooseCover.
  ///
  /// In ar, this message translates to:
  /// **'اختيار صورة'**
  String get chooseCover;

  /// No description provided for @removeCover.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الصورة'**
  String get removeCover;

  /// No description provided for @coverTooBig.
  ///
  /// In ar, this message translates to:
  /// **'الصورة أكبر من 5 م.ب. اختر صورة أصغر.'**
  String get coverTooBig;

  /// No description provided for @waitingDecisions.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, zero{لا طلبات تنتظر قرارك} one{طلب واحد ينتظر قرارك} two{طلبان ينتظران قرارك} few{{n} طلبات تنتظر قرارك} many{{n} طلباً ينتظر قرارك} other{{n} طلب ينتظر قرارك}}'**
  String waitingDecisions(int n);

  /// No description provided for @requestOf.
  ///
  /// In ar, this message translates to:
  /// **'الطلب {i} من {n}'**
  String requestOf(int i, int n);

  /// No description provided for @createdAgo.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئت {n, plural, zero{اليوم} one{أمس} two{قبل يومين} few{قبل {n} أيام} many{قبل {n} يوماً} other{قبل {n} يوم}}'**
  String createdAgo(int n);

  /// No description provided for @dateLabel.
  ///
  /// In ar, this message translates to:
  /// **'الموعد'**
  String get dateLabel;

  /// No description provided for @placeClash.
  ///
  /// In ar, this message translates to:
  /// **'المكان محجوز لفعالية أخرى: {title}، حتى {time}'**
  String placeClash(String title, String time);

  /// No description provided for @attendancePoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الحضور'**
  String get attendancePoints;

  /// No description provided for @fewer.
  ///
  /// In ar, this message translates to:
  /// **'نقاط أقل'**
  String get fewer;

  /// No description provided for @more.
  ///
  /// In ar, this message translates to:
  /// **'نقاط أكثر'**
  String get more;

  /// No description provided for @typePoints.
  ///
  /// In ar, this message translates to:
  /// **'كتابة عدد النقاط'**
  String get typePoints;

  /// No description provided for @setPointsFirst.
  ///
  /// In ar, this message translates to:
  /// **'حدّد النقاط قبل الموافقة. الصفر مقبول.'**
  String get setPointsFirst;

  /// No description provided for @reasonPlace.
  ///
  /// In ar, this message translates to:
  /// **'المكان غير متاح في هذا الموعد.'**
  String get reasonPlace;

  /// No description provided for @reasonDate.
  ///
  /// In ar, this message translates to:
  /// **'الموعد يتعارض مع الامتحانات.'**
  String get reasonDate;

  /// No description provided for @reasonInfo.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات ناقصة. أضف وصفاً أوضح.'**
  String get reasonInfo;

  /// No description provided for @allFaculties.
  ///
  /// In ar, this message translates to:
  /// **'كل الكليات'**
  String get allFaculties;

  /// No description provided for @outsideSuggestion.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح من خارج الجامعة'**
  String get outsideSuggestion;

  /// No description provided for @reportedListing.
  ///
  /// In ar, this message translates to:
  /// **'بلاغ عن فعالية'**
  String get reportedListing;

  /// No description provided for @pickRequest.
  ///
  /// In ar, this message translates to:
  /// **'اختر طلباً من القائمة'**
  String get pickRequest;

  /// No description provided for @yourClubs.
  ///
  /// In ar, this message translates to:
  /// **'أندية كليتك'**
  String get yourClubs;

  /// No description provided for @removeAdminBody.
  ///
  /// In ar, this message translates to:
  /// **'يفقد صلاحيات الإدارة لهذه الكلية فوراً.'**
  String get removeAdminBody;

  /// No description provided for @stepReached.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {i} من {n}: {name}'**
  String stepReached(int i, int n, String name);

  /// No description provided for @suggestOutsideHelp.
  ///
  /// In ar, this message translates to:
  /// **'مسابقة أو ورشة خارج الجامعة تفيد الطلبة'**
  String get suggestOutsideHelp;

  /// No description provided for @noAbout.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد وصف للنادي بعد'**
  String get noAbout;

  /// No description provided for @commonReasons.
  ///
  /// In ar, this message translates to:
  /// **'أسباب شائعة'**
  String get commonReasons;

  /// No description provided for @requestList.
  ///
  /// In ar, this message translates to:
  /// **'كل الطلبات'**
  String get requestList;

  /// No description provided for @oneRequest.
  ///
  /// In ar, this message translates to:
  /// **'عرض طلب واحد'**
  String get oneRequest;

  /// No description provided for @noOutsideAdmin.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فعاليات من خارج الجامعة'**
  String get noOutsideAdmin;

  /// No description provided for @notSetYet.
  ///
  /// In ar, this message translates to:
  /// **'غير محددة'**
  String get notSetYet;

  /// No description provided for @endsAtTime.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي {time}'**
  String endsAtTime(String time);

  /// No description provided for @untilTime.
  ///
  /// In ar, this message translates to:
  /// **'حتى {time}'**
  String untilTime(String time);

  /// No description provided for @fromGate.
  ///
  /// In ar, this message translates to:
  /// **'البوابة الرئيسية'**
  String get fromGate;

  /// No description provided for @daysLeftShort.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{آخر يوم} one{باقي يوم} two{باقي يومان} few{باقي {n} أيام} many{باقي {n} يوماً} other{باقي {n} يوم}}'**
  String daysLeftShort(int n);
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return L10nAr();
    case 'en':
      return L10nEn();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
