// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Campus Events';

  @override
  String get about => 'About';

  @override
  String get aboutBody =>
      'Campus events in one place: register, find the place, check in, and keep the details you need for the paper form.';

  @override
  String get aboutClub => 'About the club';

  @override
  String get aboutEvent => 'Details';

  @override
  String get absenceDetails => 'Absence form details';

  @override
  String get absenceExcused => 'Absence excused';

  @override
  String get absenceExcusedHelp =>
      'Lets students prepare the details for the absence form.';

  @override
  String get absenceNotAvailable => 'This event does not excuse absence';

  @override
  String get absenceNote =>
      'These details help you fill in the paper form. Your absence is excused only when the university accepts the signed form.';

  @override
  String get absenceStep1 => 'Copy the details onto the paper absence form.';

  @override
  String get absenceStep2 =>
      'Ask the course lecturer to sign it before the event.';

  @override
  String get absenceStep3 =>
      'Hand the signed form to the secretary before the event.';

  @override
  String get activeClub => 'Active club';

  @override
  String get activeClubHelp => 'An inactive club cannot add events.';

  @override
  String get add => 'Add';

  @override
  String get addAdmin => 'Add admin';

  @override
  String addAdminFor(String name) {
    return 'Add admin: $name';
  }

  @override
  String get addAdminHelp => 'The person must have signed in at least once.';

  @override
  String get addClub => 'Add club';

  @override
  String get addFaculty => 'Add faculty';

  @override
  String get addLecture => 'Add lecture';

  @override
  String get addOutside => 'Add outside event';

  @override
  String get addStaff => 'Add staff member';

  @override
  String get addStaffHelp => 'The owner of this email will be able to sign in.';

  @override
  String adminCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n admins',
      one: '1 admin',
      zero: 'No admin yet',
    );
    return '$_temp0';
  }

  @override
  String get alert => 'Alert';

  @override
  String get alertHelp =>
      'For important changes, such as a new hall. Reaches everyone, even people who turned off channel messages.';

  @override
  String get all => 'All';

  @override
  String get allowNotifications => 'Turn on notifications';

  @override
  String get alreadyIn => 'You are already checked in';

  @override
  String get alwaysInInbox =>
      'Time changes, place changes and cancellations always reach your inbox.';

  @override
  String get anyDate => 'Any date';

  @override
  String get approvals => 'Approvals';

  @override
  String get approve => 'Approve';

  @override
  String get approveAndPublish => 'Approve and publish';

  @override
  String get approveEvent => 'Approve event';

  @override
  String get approveOutsideTitle => 'Publish this event?';

  @override
  String get askOrganizer => 'The organizer can check you in by hand.';

  @override
  String get assign => 'Assign';

  @override
  String get assignHelp => 'The student must have signed in at least once.';

  @override
  String assignRole(String role) {
    return 'Assign $role';
  }

  @override
  String get attachFile => 'Attach a file or image';

  @override
  String get attended => 'Attended';

  @override
  String get attendedAction => 'Attended. View activities';

  @override
  String attendedOf(int came, int total) {
    return '$came of $total attended';
  }

  @override
  String get back => 'Back';

  @override
  String get boothName => 'Booth name';

  @override
  String get boothPin => 'Booth position';

  @override
  String get browseEvents => 'Browse events';

  @override
  String byOrganizer(String name) {
    return 'By $name';
  }

  @override
  String get cameraDenied =>
      'Scanning needs the camera. Allow it in settings, or ask the organizer to check you in by hand.';

  @override
  String get cameraFailed => 'The camera could not start';

  @override
  String get campusMap => 'Campus map';

  @override
  String get cancelEvent => 'Cancel event';

  @override
  String cancelEventBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registered students will be notified.',
      one: '1 registered student will be notified.',
      zero: 'Nobody has registered yet.',
    );
    return '$_temp0 This cannot be undone.';
  }

  @override
  String get cancelEventTitle => 'Cancel this event?';

  @override
  String get cancelRegistration => 'Cancel registration';

  @override
  String get cancelRegistrationBody =>
      'Your seat goes to the first person on the waitlist, and you will lose access to the event channel.';

  @override
  String get cancelRegistrationTitle => 'Cancel your registration?';

  @override
  String get changeLogo => 'Change logo';

  @override
  String get changePoints => 'Change points';

  @override
  String get changesLive => 'Changes saved. Students can see them now.';

  @override
  String get channel => 'Event channel';

  @override
  String get channelMessages => 'Channel messages';

  @override
  String get channelMessagesHelp =>
      'Normal messages from the organizers of your events.';

  @override
  String get checkDistance => 'Check distance';

  @override
  String get checkDistanceHelp =>
      'Asks for the phone\'s location once at check-in. It is not stored.';

  @override
  String get checkedIn => 'You are checked in';

  @override
  String checkedInCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n checked in',
      one: '1 checked in',
      zero: 'Nobody yet',
    );
    return '$_temp0';
  }

  @override
  String get checkForm => 'Some fields need your attention';

  @override
  String get checkIn => 'Check in';

  @override
  String get checkInFailed => 'Check-in did not work';

  @override
  String checkInHours(String range) {
    return 'Check-in: $range';
  }

  @override
  String get checkInStudent => 'Check in student';

  @override
  String get checkInTime => 'Check-in time';

  @override
  String get checkOrganizer =>
      'Before publishing, check that the organizer is real and the link is the official one.';

  @override
  String get city => 'City';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get club => 'Club';

  @override
  String get clubEvents => 'Club events';

  @override
  String get clubs => 'Clubs';

  @override
  String codeGoesTo(String email) {
    return 'We will send the code to $email';
  }

  @override
  String get codeHelp =>
      'No code? Check your spam folder. The code expires after 10 minutes.';

  @override
  String get codeInvalid => 'The code has 6 digits';

  @override
  String get codeLabel => 'Sign-in code';

  @override
  String get codeSentAgain => 'A new code is on its way';

  @override
  String codeSentTo(String email) {
    return 'We sent a 6-digit code to $email';
  }

  @override
  String get codeTitle => 'Enter the code';

  @override
  String get contact => 'Contact';

  @override
  String get contactClub => 'Copy the club\'s contact';

  @override
  String get contactHelp =>
      'The club\'s email or account. Students can see it, so do not use a personal number.';

  @override
  String get continueAction => 'Continue';

  @override
  String get copied => 'Copied';

  @override
  String get copyAll => 'Copy all';

  @override
  String copyField(String field) {
    return 'Copy $field';
  }

  @override
  String get copyLocation => 'Copy location';

  @override
  String get copyToForm => 'Copy these details onto the paper form';

  @override
  String get courseName => 'Course name';

  @override
  String get courseNumber => 'Course number';

  @override
  String get createEvent => 'Create event';

  @override
  String daysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left to register',
      one: '1 day left to register',
      zero: 'Registration closes today',
    );
    return '$_temp0';
  }

  @override
  String get deadline => 'Registration deadline';

  @override
  String get deadlineBeforeEnd => 'The deadline must be before the event ends';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody =>
      'Your account, registrations and activity record will be deleted for good. This cannot be undone.';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteFacultyBody =>
      'A faculty with clubs or events cannot be deleted.';

  @override
  String get deleteFacultyTitle => 'Delete this faculty?';

  @override
  String get deleteLectureTitle => 'Delete this lecture\'s details?';

  @override
  String get deletePostTitle => 'Delete this post?';

  @override
  String get deputy => 'Deputy';

  @override
  String get descriptionAr => 'Arabic description';

  @override
  String get descriptionEn => 'English description';

  @override
  String get distanceMeters => 'Allowed distance (metres)';

  @override
  String get distanceRange => 'Enter a number from 30 to 2000';

  @override
  String get doctorName => 'Lecturer\'s name';

  @override
  String get done => 'Done';

  @override
  String get draftSaved => 'Draft saved';

  @override
  String get dropPin => 'Place the booth pin';

  @override
  String get dropPinHelp => 'Tap the map where the booth will be.';

  @override
  String get edit => 'Edit';

  @override
  String get editClub => 'Edit club';

  @override
  String get edited => 'Edited';

  @override
  String get editEvent => 'Edit event';

  @override
  String get editListing => 'Edit listing';

  @override
  String get editPost => 'Edit post';

  @override
  String get emailInvalid => 'Enter a valid email, like name@example.com';

  @override
  String get endAfterStart => 'The end must be after the start';

  @override
  String get ends => 'Ends';

  @override
  String get errAlreadyAttended =>
      'You have already checked in, so you cannot cancel.';

  @override
  String get errAlreadyCheckedIn =>
      'Attendance is already recorded and the points are saved.';

  @override
  String get errAlreadyReversed => 'These points were already reversed.';

  @override
  String get errCannotCheckInSelf =>
      'You cannot check yourself in. Ask another organizer.';

  @override
  String get errCannotRemoveSelf => 'You cannot remove your own account here.';

  @override
  String get errCannotReviewOwnEvent =>
      'You cannot approve an event you created. Another admin must review it.';

  @override
  String get errCapacityBelowRegistered =>
      'More students are registered than this. Enter a larger number.';

  @override
  String get errCheckInClosed => 'Check-in for this event has closed.';

  @override
  String get errCheckInNotOpen =>
      'Check-in is not open yet. Ask the organizer when it opens.';

  @override
  String get errCodeWrong =>
      'The code is wrong or has expired. Check it, or ask for a new one.';

  @override
  String get errDuplicate => 'This already exists.';

  @override
  String get errEmailNotAllowed =>
      'This email is not allowed. Use your university email, or a staff email added by an admin.';

  @override
  String get errEventEnded => 'This event has ended.';

  @override
  String get errEventHasAttendance =>
      'Students have checked in, so this event cannot be cancelled.';

  @override
  String get errEventInPast =>
      'The event time is in the past. Choose a later time.';

  @override
  String get errEventIsClosed =>
      'This event has ended or was cancelled, so it cannot be changed.';

  @override
  String get errEventNotOpen => 'Registration is not open for this event.';

  @override
  String get errFacultyRequired => 'Choose a faculty.';

  @override
  String get errLocationRequired =>
      'This event checks that you are nearby. Allow location, then scan again.';

  @override
  String get errNotAllowed => 'Your account does not have permission for this.';

  @override
  String get errNotRegistered =>
      'You are not registered, and this event does not take walk-ins.';

  @override
  String get errOffline =>
      'No connection. Check your internet, then try again.';

  @override
  String get errOnlySuperAdminMovesClubs =>
      'Only the super admin can move a club to another faculty.';

  @override
  String get errorTitle => 'This page could not load';

  @override
  String get errPlaceRequired => 'Choose a place or drop a booth pin.';

  @override
  String get errPointsLocked =>
      'Check-in has opened, so points can no longer change.';

  @override
  String get errPointsRequired =>
      'Set the points before approving. 0 is allowed.';

  @override
  String get errProfileIncomplete =>
      'Complete your profile first: name and faculty.';

  @override
  String get errReasonRequired => 'Write a reason.';

  @override
  String get errRegistrationTypeLocked =>
      'The registration method cannot change after publishing.';

  @override
  String get errSignedOut => 'Your session ended. Sign in again.';

  @override
  String get errStudentNotFound =>
      'No account has this university number. The student must sign in first.';

  @override
  String get errStudentsOnly => 'Only students can do this.';

  @override
  String get errTokenExpired =>
      'This code has expired. Scan the one on the screen now.';

  @override
  String get errTokenInvalid =>
      'This is not a valid check-in code. Scan the one on the organizer\'s screen.';

  @override
  String get errTooFar =>
      'You are too far from the event. Move closer and scan again.';

  @override
  String get errTooManyTries =>
      'Too many tries. Wait a minute, then try again.';

  @override
  String get errUnknown => 'Something went wrong. Try again.';

  @override
  String get errUserNotFound =>
      'No account found. The person must sign in to the app first.';

  @override
  String get errWrongSource =>
      'This event uses another way to register. Refresh the page.';

  @override
  String get errWrongStatus => 'The status has changed. Refresh the page.';

  @override
  String get eventCancelled => 'This event was cancelled';

  @override
  String get eventDetails => 'Event details';

  @override
  String get eventEnded => 'This event has ended';

  @override
  String get eventPublished => 'Event published';

  @override
  String get eventRejected => 'Rejected. The reason was sent.';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get exportNote =>
      'The file holds names and university numbers. Share it only with the responsible office.';

  @override
  String get faculties => 'Faculties';

  @override
  String get facultiesAndAdmins => 'Faculties and admins';

  @override
  String get faculty => 'Faculty';

  @override
  String get facultyOnForm => 'Organizing faculty';

  @override
  String get facultyRequired => 'Choose your faculty';

  @override
  String get fee => 'Fee';

  @override
  String get feeHelp => 'In Jordanian dinars. Leave empty if it is free.';

  @override
  String feeJod(String amount) {
    return 'JOD $amount';
  }

  @override
  String get field => 'Field';

  @override
  String get fieldBusiness => 'Business';

  @override
  String get fieldDesign => 'Design';

  @override
  String get fieldEngineering => 'Engineering';

  @override
  String get fieldHealth => 'Health';

  @override
  String get fieldHumanities => 'Humanities';

  @override
  String get fieldLaw => 'Law';

  @override
  String get fieldScience => 'Science';

  @override
  String get fieldTechnology => 'Technology';

  @override
  String get fileTooBig =>
      'The file is larger than 10 MB. Choose a smaller one.';

  @override
  String get fileTypes =>
      'You can attach a PDF or an image (JPG, PNG or WebP).';

  @override
  String get filters => 'Filters';

  @override
  String floor(String floor) {
    return 'Floor $floor';
  }

  @override
  String get formActivity => 'Activity name';

  @override
  String get formClub => 'Club';

  @override
  String get formDate => 'Date';

  @override
  String get formFaculty => 'Organizing faculty';

  @override
  String get formFinishedBody =>
      'If you sent the club\'s form, we will add the event to your list and remind you.';

  @override
  String get formFinishedTitle => 'Did you finish registering?';

  @override
  String get formLink => 'Google Form link';

  @override
  String get formReason => 'Reason for absence';

  @override
  String get formSubmitted => 'Form handed in';

  @override
  String get formSubmittedNote => 'A note for yourself only.';

  @override
  String get formTime => 'Time';

  @override
  String get forYou => 'For you';

  @override
  String get free => 'Free';

  @override
  String get full => 'Full';

  @override
  String get fullName => 'Full name';

  @override
  String get fullNameHelp => 'As you write it on paper forms.';

  @override
  String get getDirections => 'Get directions';

  @override
  String googleFormBody(String host) {
    return 'The club\'s form opens on $host. After you send it, come back here to add the event to your list.';
  }

  @override
  String get googleFormNote =>
      'The club manages registration and seats in a Google Form.';

  @override
  String get googleFormTitle => 'Register with a Google Form';

  @override
  String get halls => 'Halls';

  @override
  String get happeningNow => 'Happening now';

  @override
  String get hasBooth => 'This event has a booth';

  @override
  String get hasBoothHelp => 'Mark where it stands on the map.';

  @override
  String get howToFind => 'How to find it';

  @override
  String httpsNeeded(String start) {
    return 'Enter a full link that starts with $start';
  }

  @override
  String get imageTypes => 'Choose a PNG, JPG or WebP image.';

  @override
  String get inactive => 'Inactive';

  @override
  String get inbox => 'Inbox';

  @override
  String get inPerson => 'In person';

  @override
  String get interests => 'Interests';

  @override
  String get interestsHelp => 'Optional. Helps show events that suit you.';

  @override
  String get isOnline => 'This event is online';

  @override
  String get joinWaitlist => 'Join the waitlist';

  @override
  String get keepListing => 'Keep listing';

  @override
  String get language => 'Language';

  @override
  String get leaveWaitlist => 'Leave the waitlist';

  @override
  String get leaveWaitlistTitle => 'Leave the waitlist?';

  @override
  String get licenses => 'Software licences';

  @override
  String get link => 'Link';

  @override
  String get linkFailed => 'The link could not open';

  @override
  String get listingRemoved => 'Listing removed';

  @override
  String get liveCheckIn => 'Live check-in';

  @override
  String get loading => 'Loading';

  @override
  String get locationDenied =>
      'Your position cannot be shown. Allow location in the phone\'s settings.';

  @override
  String get locationNeededBody =>
      'This event checks that you are nearby. Your location is used once, now, and is not stored.';

  @override
  String get locationNeededTitle => 'Location is needed to check in';

  @override
  String get loginLabel => 'Email or university number';

  @override
  String get logoTooBig =>
      'The logo is larger than 2 MB. Choose a smaller image.';

  @override
  String get manageEvent => 'Manage event';

  @override
  String get manualCheckIn => 'Check in by hand';

  @override
  String get manualCheckInTag => 'By hand';

  @override
  String get manualNote =>
      'For a student whose camera or connection does not work.';

  @override
  String get manualReasonHelp =>
      'The reason is saved with the name of the person who checked them in.';

  @override
  String mapCredit(String credit) {
    return 'Map data: $credit';
  }

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get markSubmitted => 'Submitted on paper';

  @override
  String get message => 'Message';

  @override
  String get messageHelp => 'A normal notification to members.';

  @override
  String meters(int n) {
    return '$n metres';
  }

  @override
  String get movePin => 'Move the booth pin';

  @override
  String get mute => 'Mute channel';

  @override
  String get mutedNote => 'Messages muted. Alerts still reach you.';

  @override
  String get myActivities => 'Activities';

  @override
  String get nameAr => 'Arabic name';

  @override
  String get nameEn => 'English name';

  @override
  String get nameRequired => 'Enter your full name';

  @override
  String get newLabel => 'New';

  @override
  String get newPost => 'New post';

  @override
  String get nextSteps => 'Next steps';

  @override
  String get noActivities => 'No activities yet';

  @override
  String get noActivitiesBody =>
      'After you check in to an event, its details are saved here.';

  @override
  String get noClubEvents => 'No events yet';

  @override
  String get noClubEventsBody =>
      'Create the first one and send it for approval.';

  @override
  String get noClubs => 'No clubs';

  @override
  String get noEvents => 'No upcoming events';

  @override
  String get noEventsBody => 'Events appear here when clubs publish them.';

  @override
  String get noLectures => 'No lectures yet';

  @override
  String get noLecturesBody => 'Add each lecture that clashes with the event.';

  @override
  String get noMapsApp => 'No maps app found';

  @override
  String noMapsAppBody(String point) {
    return 'Install a maps app, or use this location: $point';
  }

  @override
  String get none => 'None';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get noNotificationsBody =>
      'Reminders and changes to your events appear here.';

  @override
  String get noOutside => 'No outside events right now';

  @override
  String get noOutsideBody =>
      'Admins add competitions, workshops and conferences here.';

  @override
  String get noPast => 'No past events';

  @override
  String get noPlaceYet => 'The place is not set yet';

  @override
  String get noPosts => 'No messages yet';

  @override
  String get noPostsOrganizer =>
      'Send the first message to registered students.';

  @override
  String get noPostsStudent =>
      'Messages and alerts from the organizers appear here.';

  @override
  String get noRegistrations => 'Nobody has registered yet';

  @override
  String get noResults => 'No results';

  @override
  String get noResultsBody => 'Try another word or fewer filters.';

  @override
  String get noSeatLimit => 'No seat limit';

  @override
  String get noSteps => 'Steps to this hall are not written yet.';

  @override
  String get notAssigned => 'Not assigned';

  @override
  String get notAvailable => 'Not available';

  @override
  String get nothingWaiting => 'Nothing is waiting';

  @override
  String get nothingWaitingBody => 'Club events and suggestions appear here.';

  @override
  String get notificationSettings => 'Notification settings';

  @override
  String get notificationsOff =>
      'Notifications are off. You can turn them on in the phone\'s settings.';

  @override
  String get notificationsOn => 'Notifications are on';

  @override
  String get notNow => 'Not now';

  @override
  String get notOnForm => 'Place. Not needed on the paper form.';

  @override
  String get notSubmitted => 'Not submitted on paper';

  @override
  String notSubmittedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n activities not submitted on paper',
      one: '1 activity not submitted on paper',
    );
    return '$_temp0';
  }

  @override
  String get notYet => 'Not yet';

  @override
  String get noUpcoming => 'No upcoming events';

  @override
  String get noUpcomingBody => 'Events appear here after you register.';

  @override
  String get noWaitlisted => 'You are not on any waitlist';

  @override
  String get numberFromEmail =>
      'Taken from your university email. It cannot be changed.';

  @override
  String get numberNeeded => 'Enter a valid number';

  @override
  String ofCapacity(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n seats',
      one: '1 seat',
    );
    return 'of $_temp0';
  }

  @override
  String get officialSite => 'Official website';

  @override
  String officialSiteHelp(String start) {
    return 'The organizer\'s own page. Starts with $start';
  }

  @override
  String get offlineBanner => 'No connection. Showing the last saved data.';

  @override
  String get offlineTitle => 'No connection';

  @override
  String get onboardingTitle => 'Set up your account';

  @override
  String get onCampus => 'On campus';

  @override
  String get online => 'Online';

  @override
  String get onWaitlist =>
      'You are on the waitlist. We will tell you when a seat opens.';

  @override
  String get openForm => 'Open form';

  @override
  String get openOfficialSite => 'Open official website';

  @override
  String get openSettings => 'Open settings';

  @override
  String get openSite => 'Open website';

  @override
  String openSiteBody(String host) {
    return '$host will open in your browser. It is not run by the university or this app.';
  }

  @override
  String get openSiteTitle => 'Leaving the app';

  @override
  String optionalLabel(String label) {
    return '$label (optional)';
  }

  @override
  String get organizer => 'Organizer';

  @override
  String get outsideAsu => 'Outside ASU';

  @override
  String get outsideNote =>
      'Organized outside ASU. The university does not manage registration.';

  @override
  String get outsideSuggestions => 'Outside ASU suggestions';

  @override
  String get partFailed =>
      'Part of this page could not load. Pull down to refresh.';

  @override
  String get past => 'Past';

  @override
  String photoOf(String place) {
    return 'Photo of $place';
  }

  @override
  String get pilotNote => 'Student project, pilot version';

  @override
  String get pin => 'Pin';

  @override
  String get pinned => 'Pinned';

  @override
  String get pinNeeded => 'Mark the booth on the map';

  @override
  String get place => 'Place';

  @override
  String get placeUnverified =>
      'This location has not been checked on campus yet. It may not be exact.';

  @override
  String get points => 'Points';

  @override
  String get pointsByAdmin =>
      'The faculty admin sets the points and the absence label when approving.';

  @override
  String pointsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get pointsHelp => 'From 0 to 100. Locked once check-in opens.';

  @override
  String get pointsLockNote => 'Until check-in opens';

  @override
  String get pointsNotSet => 'Points not set yet';

  @override
  String get pointsRange => 'Enter a number from 0 to 100';

  @override
  String get pointsRecordedNote => 'Recorded in app after you check in';

  @override
  String get pointsReversed => 'Points reversed';

  @override
  String get pointsReversedDone => 'Points reversed. The reason was saved.';

  @override
  String get posted => 'Posted';

  @override
  String get postOptions => 'Post options';

  @override
  String get postText => 'Post text';

  @override
  String get president => 'President';

  @override
  String get printPdf => 'Print PDF';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get publish => 'Publish';

  @override
  String get publishedEditNote =>
      'This event is published. You can change the time, place, description and seats. Registered students are alerted about time and place.';

  @override
  String get qrChanges =>
      'The code changes every 30 seconds, so a photo of it will not work later.';

  @override
  String get qrLabel => 'Check-in code. Students scan it in the app.';

  @override
  String get readOnlyChannel => 'Only organizers can post here.';

  @override
  String get reason => 'Reason';

  @override
  String reasonGiven(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get recordedInApp => 'Recorded in app';

  @override
  String get recordedInAppNote =>
      'These points are recorded in the app only. The university counts them after it accepts your paper form.';

  @override
  String get register => 'Register';

  @override
  String get registered => 'Registered';

  @override
  String registeredCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registered',
      one: '1 registered',
      zero: 'nobody registered',
    );
    return '$_temp0';
  }

  @override
  String get registerOnSite => 'You register on the organizer\'s website.';

  @override
  String get registration => 'Registration';

  @override
  String get registrationCancelled => 'Registration cancelled';

  @override
  String get registrationClosed => 'Registration closed';

  @override
  String get registrationsAndAttendance => 'Registrations and attendance';

  @override
  String get reject => 'Reject';

  @override
  String rejectedBecause(String reason) {
    return 'Rejected: $reason';
  }

  @override
  String get rejectHelp => 'The club will see this reason.';

  @override
  String get rejectTitle => 'Reject request';

  @override
  String get reminders => 'Reminders';

  @override
  String get remindersHelp => 'One day and one hour before an event.';

  @override
  String get remove => 'Remove';

  @override
  String get removeAdmin => 'Remove admin';

  @override
  String get removedFromSaved => 'Removed from saved';

  @override
  String get removeFile => 'Remove file';

  @override
  String get removeLeaderBody => 'They lose access to the club tools at once.';

  @override
  String removeLeaderTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeListing => 'Remove listing';

  @override
  String get removeListingTitle => 'Remove this listing from the app?';

  @override
  String removeRole(String role) {
    return 'Remove $role';
  }

  @override
  String get removeStaff => 'Remove staff member';

  @override
  String get removeStaffBody =>
      'Their account and roles are deleted, and they can no longer sign in.';

  @override
  String get reportClosed => 'Report closed';

  @override
  String reportedBecause(String reason) {
    return 'Reported: $reason';
  }

  @override
  String get reportHelp =>
      'For example: the link is broken, or the organizer looks fake.';

  @override
  String get reportListing => 'Report this listing';

  @override
  String get reportReason => 'What is wrong?';

  @override
  String get reports => 'Reports';

  @override
  String get reportSent => 'Thank you. The report was sent to the admins.';

  @override
  String get reportTitle => 'Report listing';

  @override
  String get requiredField => 'This field is required';

  @override
  String get resendCode => 'Send a new code';

  @override
  String resendIn(int n) {
    return 'New code in $n s';
  }

  @override
  String get retry => 'Try again';

  @override
  String reversedBecause(String reason) {
    return 'Points reversed. Reason: $reason';
  }

  @override
  String get reversePoints => 'Reverse points';

  @override
  String reversePointsTitle(String name) {
    return 'Reverse points for $name';
  }

  @override
  String get review => 'Review';

  @override
  String get rosterPrivacy =>
      'Only organizers and admins see names and university numbers.';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get saved => 'Saved';

  @override
  String get savedOutside => 'Saved from outside ASU';

  @override
  String get saveDraft => 'Save draft';

  @override
  String get savedWithReminder =>
      'Saved. We will remind you before registration closes and before the event.';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get scanCode => 'Scan check-in code';

  @override
  String get scanHelp =>
      'Point the camera at the code on the organizer\'s screen.';

  @override
  String get searchHint => 'Search events or clubs';

  @override
  String seatCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n seats',
      one: '1 seat',
    );
    return '$_temp0';
  }

  @override
  String get seats => 'Seats';

  @override
  String get seatsByClub => 'The club manages seats in its Google Form';

  @override
  String get seatsHelp => 'Leave empty for no limit.';

  @override
  String seatsLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n seats left',
      one: '1 seat left',
      zero: 'No seats left',
    );
    return '$_temp0';
  }

  @override
  String get sendAlert => 'Send alert';

  @override
  String get sendCode => 'Send sign-in code';

  @override
  String get sendMessage => 'Send message';

  @override
  String get sendReport => 'Send report';

  @override
  String get sendSuggestion => 'Send suggestion';

  @override
  String get sentForApproval => 'Sent for approval';

  @override
  String get settings => 'Settings';

  @override
  String get showMyPosition => 'Show my position';

  @override
  String get showOnMap => 'Show on map';

  @override
  String get showResults => 'Show results';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInBody =>
      'No password needed. We send a code to your university email.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signPaperToo =>
      'If the organizer has a paper attendance list, sign it too.';

  @override
  String get staffEmail => 'Staff email';

  @override
  String get staffSignIn => 'Staff sign-in';

  @override
  String get staffWhoCanSignIn => 'Staff who can sign in';

  @override
  String get start => 'Start';

  @override
  String get starts => 'Starts';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusPending => 'Waiting for approval';

  @override
  String get statusPublished => 'Published';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get studentCheckedIn => 'Student checked in';

  @override
  String get studentNumber => 'University number';

  @override
  String get studentNumberInvalid =>
      'Enter your university number, digits only';

  @override
  String get studentSignIn => 'Student sign-in';

  @override
  String get submitForApproval => 'Send for approval';

  @override
  String get submittedNote =>
      'A personal note to track what you handed in. It is not sent to the university.';

  @override
  String get submittedOnPaper => 'Submitted on paper';

  @override
  String get suggestionSent => 'Suggestion sent for approval';

  @override
  String get suggestNote =>
      'The faculty admin reviews this before students see it.';

  @override
  String get suggestOutside => 'Suggest an outside event';

  @override
  String get tabHome => 'Home';

  @override
  String get tabMap => 'Map';

  @override
  String get tabMyEvents => 'My Events';

  @override
  String get teamSize => 'Team size';

  @override
  String get titleAr => 'Arabic title';

  @override
  String get titleEn => 'English title';

  @override
  String get today => 'Today';

  @override
  String get type => 'Type';

  @override
  String get typeCompetition => 'Competition';

  @override
  String get typeConference => 'Conference';

  @override
  String get typeCultural => 'Cultural';

  @override
  String get typeExhibition => 'Exhibition';

  @override
  String get typeHackathon => 'Hackathon';

  @override
  String get typeLecture => 'Lecture';

  @override
  String get typeOther => 'Other';

  @override
  String get typeSports => 'Sports';

  @override
  String get typeVolunteering => 'Volunteering';

  @override
  String get typeWorkshop => 'Workshop';

  @override
  String get undoSubmitted => 'Undo submitted';

  @override
  String get universityLogo => 'University logo';

  @override
  String get universityWide => 'University-wide';

  @override
  String get unmute => 'Unmute channel';

  @override
  String get unmuted => 'Channel messages are back on';

  @override
  String get unpin => 'Unpin';

  @override
  String unreadCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n unread',
      one: '1 unread',
      zero: 'Nothing new',
    );
    return '$_temp0';
  }

  @override
  String get unsave => 'Remove from saved';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get useGoogleForm => 'Register with a Google Form';

  @override
  String get useGoogleFormHelp => 'The app does not manage seats in this case.';

  @override
  String get usePin => 'Use this position';

  @override
  String get viewAsStudent => 'View as a student';

  @override
  String get waitingForAdmin => 'Waiting for the faculty admin.';

  @override
  String get waitlisted => 'Waitlist';

  @override
  String get waitlistNote =>
      'If a seat opens, it goes to you automatically and we tell you.';

  @override
  String get walkIns => 'Allow walk-ins';

  @override
  String get walkInsAllowed => 'Walk-ins are welcome';

  @override
  String get walkInsHelp => 'Any student can scan the code at the door.';

  @override
  String get whoCanJoin => 'Who can join';

  @override
  String get whyNotifications =>
      'Turn on notifications to get a reminder before the event, and an alert if the time or place changes.';

  @override
  String get yes => 'Yes';

  @override
  String get youAreRegistered => 'You are registered';

  @override
  String get youAreWaitlisted => 'You are on the waitlist';

  @override
  String get yourPosition => 'Your position';

  @override
  String get savedToMyEvents => 'Saved to My Events';

  @override
  String get changesSavedPending =>
      'Changes saved. The event is still waiting for approval.';

  @override
  String get formSent => 'I sent the form';

  @override
  String get editDetails => 'Edit details';

  @override
  String get detailsSaved => 'Details saved';

  @override
  String get cancelFormBody =>
      'The event leaves your list and you lose its channel. To cancel the form itself, contact the club.';

  @override
  String get leftWaitlist => 'You left the waitlist';

  @override
  String get noInterestMatch => 'No upcoming events match your interests';

  @override
  String get showAllEvents => 'Show all events';

  @override
  String get workspaceStudent => 'Student';

  @override
  String get workspaceAdmin => 'Admin';

  @override
  String get account => 'Account';

  @override
  String get switchTo => 'Switch to';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get yourData => 'Your data';

  @override
  String get yourDataBody =>
      'Deleting the account removes your name, registrations and event records from the app.';

  @override
  String get tabInbox => 'Inbox';

  @override
  String get tabToday => 'Today';

  @override
  String get tabEvents => 'Events';

  @override
  String get tabClub => 'Club';

  @override
  String get tabReview => 'Review';

  @override
  String get tabClubs => 'Clubs';

  @override
  String get tabPeople => 'People';

  @override
  String hello(String name) {
    return 'Hello, $name';
  }

  @override
  String get search => 'Search';

  @override
  String get nextUp => 'Next up';

  @override
  String get startsSoon => 'Coming up';

  @override
  String get directions => 'Directions';

  @override
  String get details => 'Details';

  @override
  String get checkedInStatus => 'Checked in';

  @override
  String dayEvents(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n events',
      one: '1 event',
      zero: 'no events',
    );
    return '$_temp0';
  }

  @override
  String get nothingOnDay => 'No other events on this day';

  @override
  String get laterEvents => 'After that';

  @override
  String get howToGetThere => 'How do you get there?';

  @override
  String get stepsWithPictures => 'Steps with pictures from the nearest gate';

  @override
  String get mapAndGoogle => 'The place on the map and Google Maps';

  @override
  String get includesExcuse => 'Excuses you from your lectures';

  @override
  String get attendedTab => 'Attended';

  @override
  String get notAttended => 'Not attended';

  @override
  String get eventsAttended => 'Events you attended';

  @override
  String pointsWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'points',
      one: 'point',
    );
    return '$_temp0';
  }

  @override
  String recordedFrom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n events',
      one: '1 event',
    );
    return 'Recorded in app from $_temp0';
  }

  @override
  String formsLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n forms left',
      one: '1 form left',
      zero: 'No forms left',
    );
    return '$_temp0';
  }

  @override
  String get formsReady => 'The details are ready to copy';

  @override
  String get begin => 'Start';

  @override
  String get handedIn => 'Handed in';

  @override
  String get notHandedIn => 'Not handed in';

  @override
  String get paperForm => 'Paper form details';

  @override
  String get checkedInNote =>
      'Saved in My Events. After the event, copy its details onto the paper points form.';

  @override
  String get showMyEvents => 'Show My Events';

  @override
  String timeLine(String time) {
    return 'At $time';
  }

  @override
  String wayTo(String place) {
    return 'The way to $place';
  }

  @override
  String walkMinutes(String place, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '1 minute',
    );
    return '$place, about $_temp0 on foot';
  }

  @override
  String get whereFrom => 'Where do you start?';

  @override
  String get fromFaculty => 'My faculty';

  @override
  String get fromParking => 'Parking';

  @override
  String get stepFree => 'Step-free route';

  @override
  String get startWalking => 'Start walking';

  @override
  String get googleMaps => 'Google Maps';

  @override
  String stepOf(int i, int n) {
    return '$i of $n';
  }

  @override
  String get nextStep => 'Next';

  @override
  String get previousStep => 'Previous';

  @override
  String get closeSteps => 'Close the steps';

  @override
  String get cantFind => 'I can\'t find the place';

  @override
  String get stepsUnverified =>
      'Nobody has walked this route on campus yet, so it may not be exact.';

  @override
  String get noStepsUseMap =>
      'Steps to this place are not written yet. Use the map or Google Maps.';

  @override
  String get askInChannel => 'Ask the organizers in the event channel';

  @override
  String get mapList => 'Show as a list';

  @override
  String get mapView => 'Show the map';

  @override
  String get places => 'Places';

  @override
  String get startCheckIn => 'Start check-in';

  @override
  String get attendanceList => 'Attendance';

  @override
  String get needsAttention => 'Needs your attention';

  @override
  String get cameWord => 'Checked in';

  @override
  String outOf(int n) {
    return 'of $n';
  }

  @override
  String get nothingNeedsYou => 'Nothing needs you right now';

  @override
  String get noEventNow => 'The club has no upcoming event';

  @override
  String get missingPlace => 'The place is missing';

  @override
  String get notSentYet => 'Not sent for approval yet';

  @override
  String get waitingReply => 'Waiting for the admin';

  @override
  String get registeredWord => 'Registered';

  @override
  String get seatsWord => 'Seats';

  @override
  String get attendedWord => 'Attended';

  @override
  String get unlimited => 'No limit';

  @override
  String get otherToday => 'Other events soon';

  @override
  String get stepWhat => 'What is it?';

  @override
  String get stepWhen => 'When and where';

  @override
  String get stepRegistration => 'Registration';

  @override
  String get stepPreview => 'Preview';

  @override
  String get previewNote =>
      'This is what students see. Check it, then send it.';

  @override
  String get continueStep => 'Continue';

  @override
  String get draftRestored => 'We brought back what you wrote last time.';

  @override
  String get startOver => 'Start over';

  @override
  String get savedOnPhone =>
      'What you write is saved on this phone automatically.';

  @override
  String get coverPhoto => 'Cover photo';

  @override
  String get coverHelp =>
      'Optional. Without one, we show a drawing for this type of event.';

  @override
  String get chooseCover => 'Choose a photo';

  @override
  String get removeCover => 'Remove photo';

  @override
  String get coverTooBig =>
      'The photo is larger than 5 MB. Choose a smaller one.';

  @override
  String waitingDecisions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n requests are waiting for you',
      one: '1 request is waiting for you',
      zero: 'Nothing is waiting for you',
    );
    return '$_temp0';
  }

  @override
  String requestOf(int i, int n) {
    return 'Request $i of $n';
  }

  @override
  String createdAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: 'yesterday',
      zero: 'today',
    );
    return 'created $_temp0';
  }

  @override
  String get dateLabel => 'Date';

  @override
  String placeClash(String title, String time) {
    return 'The place is taken by another event: $title, until $time';
  }

  @override
  String get attendancePoints => 'Attendance points';

  @override
  String get fewer => 'Fewer points';

  @override
  String get more => 'More points';

  @override
  String get typePoints => 'Type the points';

  @override
  String get setPointsFirst =>
      'Set the points before you approve. 0 is allowed.';

  @override
  String get reasonPlace => 'The place is not free at that time.';

  @override
  String get reasonDate => 'The date clashes with exams.';

  @override
  String get reasonInfo =>
      'Some information is missing. Add a clearer description.';

  @override
  String get allFaculties => 'All faculties';

  @override
  String get outsideSuggestion => 'Outside ASU suggestion';

  @override
  String get reportedListing => 'Reported listing';

  @override
  String get pickRequest => 'Choose a request from the list';

  @override
  String get yourClubs => 'Your faculty\'s clubs';

  @override
  String get removeAdminBody =>
      'They lose admin rights for this faculty at once.';

  @override
  String stepReached(int i, int n, String name) {
    return 'Step $i of $n: $name';
  }

  @override
  String get suggestOutsideHelp =>
      'A contest or workshop outside ASU that helps students';

  @override
  String get noAbout => 'The club has no description yet';

  @override
  String get commonReasons => 'Common reasons';

  @override
  String get requestList => 'All requests';

  @override
  String get oneRequest => 'One request at a time';

  @override
  String get noOutsideAdmin => 'No outside events';

  @override
  String get notSetYet => 'Not set';

  @override
  String endsAtTime(String time) {
    return 'Ends $time';
  }

  @override
  String untilTime(String time) {
    return 'until $time';
  }

  @override
  String get fromGate => 'Main gate';

  @override
  String daysLeftShort(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left',
      one: '1 day left',
      zero: 'Last day',
    );
    return '$_temp0';
  }
}
