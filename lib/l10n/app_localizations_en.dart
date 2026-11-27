// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'UptimeX';

  @override
  String get storeTitle => 'UptimeX by Car & General';

  @override
  String get tagline => 'Keep every machine running.';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Use your Car & General technician account.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get signingIn => 'Signing in';

  @override
  String get emailRequired => 'Enter your email';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get invalidCredentials => 'Email or password is incorrect';

  @override
  String get loginFailedTitle => 'Couldn\'t sign in';

  @override
  String get forgotPasswordHint => 'Forgot your password? Contact your service coordinator.';

  @override
  String get sessionExpiredTitle => 'Your session expired';

  @override
  String get sessionExpiredDetail => 'Sign in to keep syncing. Unsent work stays on this phone.';

  @override
  String get signedOutTitle => 'You\'re signed out';

  @override
  String get errorNoConnection => 'No connection. Check your signal and try again.';

  @override
  String get errorTimeout => 'The server took too long to answer. Try again.';

  @override
  String get errorBadCertificate => 'Couldn\'t make a secure connection to the server.';

  @override
  String get errorUnauthorized => 'Your session expired. Sign in again.';

  @override
  String get errorForbidden => 'You don\'t have access to this.';

  @override
  String get errorNotFound => 'This item no longer exists.';

  @override
  String get errorConflict => 'This changed in the office. Refresh to see the latest.';

  @override
  String get errorServer => 'The server had a problem. Try again in a moment.';

  @override
  String get errorValidation => 'Check the highlighted fields.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get greetingMorningNoName => 'Good morning';

  @override
  String get greetingAfternoonNoName => 'Good afternoon';

  @override
  String get greetingEveningNoName => 'Good evening';

  @override
  String get profileStaleTitle => 'Showing saved details';

  @override
  String get profileStaleDetail => 'Your profile will refresh when you have signal.';

  @override
  String get retry => 'Retry';

  @override
  String get profileTitle => 'Profile';

  @override
  String get openProfile => 'Open profile';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get account => 'Account';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutAll => 'Sign out on all devices';

  @override
  String get signOutAllConfirmTitle => 'Sign out on all devices?';

  @override
  String get signOutAllConfirmBody => 'This signs you out on every phone and tablet, including this one.';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmBody => 'You\'ll need your email and password to sign back in.';

  @override
  String get cancel => 'Cancel';

  @override
  String get about => 'About';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String environment(String name) {
    return 'Environment: $name';
  }

  @override
  String get navToday => 'Today';

  @override
  String get navJobs => 'Jobs';

  @override
  String get statToDo => 'To do';

  @override
  String get statInProgress => 'In progress';

  @override
  String get statPaused => 'Paused';

  @override
  String completedThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs completed this month',
      one: '1 job completed this month',
      zero: 'No jobs completed this month',
    );
    return '$_temp0';
  }

  @override
  String get dayProgressLabel => 'Today\'s workload';

  @override
  String get currentJob => 'Current job';

  @override
  String get nextJob => 'Next job';

  @override
  String get upNext => 'Up next';

  @override
  String get noActiveJobsTitle => 'No jobs assigned';

  @override
  String get noActiveJobsDetail => 'New jobs from the office will appear here. Pull down to refresh.';

  @override
  String get openJob => 'Open job';

  @override
  String get viewDetails => 'View details';

  @override
  String get navigate => 'Navigate';

  @override
  String get callCustomer => 'Call customer';

  @override
  String get couldNotOpenMaps => 'Couldn\'t open maps on this phone.';

  @override
  String get couldNotStartCall => 'Couldn\'t start a call on this phone.';

  @override
  String get scheduleToday => 'Today';

  @override
  String get scheduleTomorrow => 'Tomorrow';

  @override
  String scheduleOverdue(String date) {
    return 'Overdue · $date';
  }

  @override
  String get scheduleUnscheduled => 'Not scheduled';

  @override
  String scheduleWithTime(String day, String time) {
    return '$day · $time';
  }

  @override
  String get statusDispatched => 'Dispatched';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusInvoiced => 'Invoiced';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String priorityLabel(String priority) {
    return 'Priority: $priority';
  }

  @override
  String get jobsTitle => 'Jobs';

  @override
  String get tabActive => 'Active';

  @override
  String get tabHistory => 'History';

  @override
  String get noHistoryTitle => 'No completed jobs yet';

  @override
  String get noHistoryDetail => 'Jobs you finish will be listed here.';

  @override
  String get loadMoreFailed => 'Couldn\'t load more jobs.';

  @override
  String get loadFailedTitle => 'Couldn\'t load';

  @override
  String jobTitle(String number) {
    return 'Job $number';
  }

  @override
  String get stepAssigned => 'Assigned';

  @override
  String get stepWorking => 'Working';

  @override
  String get stepDone => 'Done';

  @override
  String get readOnlyCompleted => 'This job is completed. It can\'t be changed.';

  @override
  String get readOnlyCancelled => 'The office cancelled this job. It can\'t be changed.';

  @override
  String pausedBannerTitle(String reason) {
    return 'Paused: $reason';
  }

  @override
  String get pausedNoReason => 'Paused';

  @override
  String pausedSince(String time) {
    return 'Since $time';
  }

  @override
  String get sectionProblem => 'Problem reported';

  @override
  String get sectionCustomerSite => 'Customer and site';

  @override
  String get sectionSchedule => 'Schedule';

  @override
  String get sectionEquipment => 'Equipment';

  @override
  String get sectionNotes => 'Notes';

  @override
  String get sectionParts => 'Parts';

  @override
  String get sectionPhotos => 'Photos';

  @override
  String get sectionTime => 'Time';

  @override
  String get sectionActivity => 'Activity';

  @override
  String get fieldCustomer => 'Customer';

  @override
  String get fieldCompany => 'Company';

  @override
  String get fieldContact => 'Contact';

  @override
  String get fieldPhone => 'Phone';

  @override
  String get fieldSite => 'Site';

  @override
  String get fieldAddress => 'Address';

  @override
  String get fieldTown => 'Town';

  @override
  String get fieldSiteNotes => 'Site notes';

  @override
  String get fieldScheduled => 'Scheduled';

  @override
  String get fieldRequested => 'Requested';

  @override
  String get fieldExpectedDuration => 'Expected duration';

  @override
  String get fieldType => 'Job type';

  @override
  String get fieldEquipment => 'Equipment';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldManufacturer => 'Manufacturer';

  @override
  String get fieldSerial => 'Serial number';

  @override
  String get fieldProductLine => 'Product line';

  @override
  String get fieldTechnicianNotes => 'Technician notes';

  @override
  String get fieldCustomerComments => 'Customer comments';

  @override
  String get fieldDispatched => 'Dispatched';

  @override
  String get fieldArrived => 'Arrived';

  @override
  String get fieldStarted => 'Started';

  @override
  String get fieldPaused => 'Paused';

  @override
  String get fieldCompleted => 'Completed';

  @override
  String get fieldTravel => 'Travel';

  @override
  String get fieldWork => 'Work';

  @override
  String get fieldBreak => 'Break';

  @override
  String get partsNone => 'No parts added yet.';

  @override
  String partsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String partsTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String get photosNone => 'No photos yet.';

  @override
  String photosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get signatureRequiredNote => 'A customer signature is needed to complete this job.';

  @override
  String get signatureCaptured => 'Customer signature captured.';

  @override
  String get timeNone => 'No time recorded yet.';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String hoursMinutesShort(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String byPerson(String name) {
    return 'by $name';
  }

  @override
  String get startJob => 'Start job';

  @override
  String get pauseJob => 'Pause';

  @override
  String get resumeJob => 'Resume job';

  @override
  String get completeJob => 'Complete job';

  @override
  String get startingJob => 'Starting…';

  @override
  String get pausingJob => 'Pausing…';

  @override
  String get resumingJob => 'Resuming…';

  @override
  String get jobStarted => 'Job started. The work timer is running.';

  @override
  String get jobPaused => 'Job paused. The work timer has stopped.';

  @override
  String get jobResumed => 'Job resumed. The work timer is running.';

  @override
  String get workTime => 'Work time';

  @override
  String get workTimeRunning => 'Running';

  @override
  String get workTimeStopped => 'Stopped';

  @override
  String workTimeSemantics(String duration, String state) {
    return 'Work time: $duration, $state';
  }

  @override
  String timerStoppedAt(String duration) {
    return 'Timer stopped at $duration.';
  }

  @override
  String get pauseSheetTitle => 'Why are you pausing?';

  @override
  String get pauseSheetDetail => 'The office sees this reason. The work timer stops until you resume.';

  @override
  String get pauseReasonLabel => 'Reason';

  @override
  String get pauseReasonRequired => 'Enter a reason to pause.';

  @override
  String get reasonWaitingParts => 'Waiting for parts';

  @override
  String get reasonWaitingCustomer => 'Waiting for customer';

  @override
  String get reasonBreak => 'Break';

  @override
  String get reasonEndOfDay => 'End of working day';

  @override
  String get otherJobInProgressTitle => 'Another job is in progress';

  @override
  String otherJobInProgressDetail(String number) {
    return '$number is in progress. Pause or complete it first: you can work on one job at a time.';
  }

  @override
  String openOtherJob(String number) {
    return 'Open $number';
  }

  @override
  String get close => 'Close';

  @override
  String get otherDayTitle => 'Scheduled for another day';

  @override
  String otherDayDetail(String date) {
    return 'This job is scheduled for $date. Start it anyway?';
  }

  @override
  String get startAnyway => 'Start anyway';

  @override
  String get addPart => 'Add part';

  @override
  String get addPartTitle => 'Add a part';

  @override
  String get partsSearchHint => 'Part name or code';

  @override
  String get partsSearchPrompt => 'Type at least 2 letters of a part name or code.';

  @override
  String partsNoResults(String query) {
    return 'No parts match “$query”.';
  }

  @override
  String partsProductLine(String productLine) {
    return '$productLine parts';
  }

  @override
  String get priceOnRequest => 'Price on request';

  @override
  String inStock(String count) {
    return '$count in stock';
  }

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String quantityValue(String quantity) {
    return 'Qty $quantity';
  }

  @override
  String get decreaseQuantity => 'Decrease quantity';

  @override
  String get increaseQuantity => 'Increase quantity';

  @override
  String stockWarning(String count) {
    return 'Only $count in stock. The office will check the quantity.';
  }

  @override
  String get addToJob => 'Add to job';

  @override
  String get addingPart => 'Adding…';

  @override
  String get partAdded => 'Part added.';

  @override
  String removePart(String name) {
    return 'Remove $name';
  }

  @override
  String get removePartConfirmTitle => 'Remove this part?';

  @override
  String removePartConfirmBody(String name) {
    return '$name will be taken off this job.';
  }

  @override
  String get removeAction => 'Remove';

  @override
  String get partRemoved => 'Part removed.';

  @override
  String get unnamedPart => 'Part';

  @override
  String get addPhotos => 'Add photos';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get photoCaptionLabel => 'Caption (optional)';

  @override
  String get photoCaptionHint => 'e.g. Worn belt before replacement';

  @override
  String uploadPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Upload $count photos',
      one: 'Upload 1 photo',
    );
    return '$_temp0';
  }

  @override
  String get photosUploaded => 'Photos uploaded.';

  @override
  String get cameraDenied => 'Camera access is off. Turn it on in your phone\'s settings.';

  @override
  String get galleryDenied => 'Photo access is off. Turn it on in your phone\'s settings.';

  @override
  String get photoLoadFailed => 'Couldn\'t load this photo.';

  @override
  String photoOf(int index, int count) {
    return 'Photo $index of $count';
  }

  @override
  String get removeFromSelection => 'Remove from selection';

  @override
  String openPhoto(int index) {
    return 'Open photo $index';
  }

  @override
  String get sectionSignature => 'Customer signature';

  @override
  String get captureSignature => 'Capture signature';

  @override
  String get signAgain => 'Sign again';

  @override
  String get signatureInstruction => 'Ask the customer to sign inside the box.';

  @override
  String get signatureAreaSemantics => 'Signature area. Draw with a finger.';

  @override
  String get undoAction => 'Undo';

  @override
  String get clearAction => 'Clear';

  @override
  String get saveSignature => 'Save signature';

  @override
  String get signatureTooShort => 'Draw a full signature to save.';

  @override
  String get signatureSavedLocal => 'Saved on this phone. It\'s sent when you complete the job.';

  @override
  String get signatureSaved => 'Signature saved.';

  @override
  String get deleteSignature => 'Delete signature';

  @override
  String get deleteSignatureConfirmTitle => 'Delete the customer\'s signature?';

  @override
  String get deleteSignatureConfirmBody => 'The customer will need to sign again before you can complete the job.';

  @override
  String get discardSignatureTitle => 'Discard this signature?';

  @override
  String get discardSignatureBody => 'The customer\'s signature hasn\'t been saved yet.';

  @override
  String get keepSigning => 'Keep signing';

  @override
  String get discardChangesTitle => 'Discard your changes?';

  @override
  String get discardChangesBody => 'What you\'ve entered here hasn\'t been sent and will be lost.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get signatureLoadFailed => 'Couldn\'t load the signature.';

  @override
  String signedBy(String name) {
    return 'Signed by $name';
  }

  @override
  String get completeTitle => 'Complete job';

  @override
  String stepCounter(int current, int total, String name) {
    return 'Step $current of $total · $name';
  }

  @override
  String get stepChecklist => 'Checklist';

  @override
  String get stepParts => 'Parts';

  @override
  String get stepPhotos => 'Photos';

  @override
  String get stepNotes => 'Notes and time';

  @override
  String get stepSignature => 'Signature';

  @override
  String get stepReview => 'Review';

  @override
  String get nextAction => 'Next';

  @override
  String get backAction => 'Back';

  @override
  String get submitCompletion => 'Submit and complete';

  @override
  String get submittingCompletion => 'Submitting…';

  @override
  String get draftSaving => 'Saving draft…';

  @override
  String get draftSaved => 'Draft saved';

  @override
  String get draftNotSaved => 'Not saved yet. It\'s kept on this phone.';

  @override
  String get partsStepHint => 'Parts are added to the job straight away.';

  @override
  String get photosStepHint => 'Photos upload to the job straight away.';

  @override
  String get technicianNotesLabel => 'Work done';

  @override
  String get technicianNotesHint => 'What you found and what you did';

  @override
  String get customerCommentsLabel => 'Customer comments (optional)';

  @override
  String get travelMinutesLabel => 'Travel';

  @override
  String get workMinutesLabel => 'Work';

  @override
  String get breakMinutesLabel => 'Breaks';

  @override
  String get minutesSuffix => 'min';

  @override
  String get timeHeading => 'Time spent (minutes)';

  @override
  String get timePrefilledNote => 'Work and break time come from the job timer. Change them if needed.';

  @override
  String get minutesInvalid => 'Enter whole minutes, from 0 up to a week.';

  @override
  String get notesRequired => 'Describe the work done.';

  @override
  String get workRequired => 'Enter the work time.';

  @override
  String get answerRequired => 'Answer this question.';

  @override
  String get requiredSuffix => '(required)';

  @override
  String get fieldUnsupported => 'This question can\'t be answered in the app yet.';

  @override
  String get choosePlaceholder => 'Choose…';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get signatureOptionalNote => 'This job doesn\'t need a signature, but you can add one.';

  @override
  String get reviewIssuesTitle => 'Fix before submitting';

  @override
  String get reviewReady => 'Everything needed is filled in.';

  @override
  String get fixAction => 'Fix';

  @override
  String issueRequiredAnswer(String question) {
    return 'Answer “$question”';
  }

  @override
  String get issueNotesMissing => 'Add notes on the work done';

  @override
  String get issueWorkMissing => 'Enter the work time';

  @override
  String get issueMinutesInvalid => 'Check the time values';

  @override
  String get issueSignatureMissing => 'Get the customer\'s signature';

  @override
  String reviewAnswers(int answered, int total) {
    return '$answered of $total questions answered';
  }

  @override
  String reviewTime(String travel, String work, String breaks) {
    return 'Travel $travel · Work $work · Breaks $breaks';
  }

  @override
  String get reviewNoTime => '—';

  @override
  String get reviewSignatureReady => 'Signature captured';

  @override
  String get reviewSignatureNone => 'No signature';

  @override
  String get largeTotalTitle => 'Check the time';

  @override
  String largeTotalBody(String duration) {
    return 'That\'s $duration in total. Submit anyway?';
  }

  @override
  String get submitAnyway => 'Submit anyway';

  @override
  String get jobCompleted => 'Job completed.';

  @override
  String get reportKeptOnPhone => 'Your report is kept on this phone.';

  @override
  String get completeNotAllowed => 'This job can\'t be completed right now. Resume it first if it\'s paused.';

  @override
  String get savedOnPhone => 'Saved on this phone. It syncs when you have signal.';

  @override
  String get completedOffline => 'Saved on this phone. The job completes when you have signal.';

  @override
  String get photosQueued => 'Saved on this phone. The photos upload when you have signal.';

  @override
  String photosWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos on this phone',
      one: '1 photo on this phone',
    );
    return '$_temp0';
  }

  @override
  String get photoStateWaiting => 'Waiting to upload';

  @override
  String get photoStateUploading => 'Uploading';

  @override
  String get photoStateFailed => 'Couldn\'t upload';

  @override
  String get photoStateMissing => 'File missing';

  @override
  String get reviewAction => 'Review';

  @override
  String get bannerOfflineTitle => 'You\'re offline';

  @override
  String get bannerOfflineDetail => 'Changes are saved on this phone and will sync later.';

  @override
  String bannerSyncingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Syncing $count changes…',
      one: 'Syncing 1 change…',
    );
    return '$_temp0';
  }

  @override
  String bannerPendingUploadsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos waiting to upload',
      one: '1 photo waiting to upload',
    );
    return '$_temp0';
  }

  @override
  String get bannerPendingUploadsDetail => 'They\'ll send when you have signal.';

  @override
  String bannerFailedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes couldn\'t sync',
      one: '1 change couldn\'t sync',
    );
    return '$_temp0';
  }

  @override
  String bannerFailedDetail(String what) {
    return '$what. Your work is still saved here.';
  }

  @override
  String bannerConflictTitle(String job) {
    return 'The office changed job $job';
  }

  @override
  String bannerConflictDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count unsent changes for it.',
      one: 'You have 1 unsent change for it.',
    );
    return '$_temp0';
  }

  @override
  String get keepMyWork => 'Keep my work';

  @override
  String get useOfficeVersion => 'Use office version';

  @override
  String get bannerSyncedTitle => 'All changes synced';

  @override
  String get conflictKeptMine => 'Your work is kept on this phone under Sync > Recovered work.';

  @override
  String get conflictUsedOffice => 'Showing the office version. A copy of your work is under Sync > Recovered work.';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncChanges => 'Changes';

  @override
  String get syncPhotos => 'Photos';

  @override
  String get syncRecovered => 'Recovered work';

  @override
  String get syncRecoveredHint => 'Kept after a conflict so no work is lost. Copy what you need, then delete it.';

  @override
  String get syncNothing => 'Everything is synced.';

  @override
  String syncWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items waiting',
      one: '1 item waiting',
      zero: 'Nothing waiting',
    );
    return '$_temp0';
  }

  @override
  String get mutStart => 'Start job';

  @override
  String mutPause(String reason) {
    return 'Pause: $reason';
  }

  @override
  String get mutResume => 'Resume job';

  @override
  String get mutSaveReport => 'Save report';

  @override
  String mutAddPart(String name, String quantity) {
    return 'Add part $name × $quantity';
  }

  @override
  String mutRemovePart(String name) {
    return 'Remove part $name';
  }

  @override
  String get mutComplete => 'Complete job';

  @override
  String get mutPhoto => 'Photo';

  @override
  String jobRef(String job) {
    return 'Job $job';
  }

  @override
  String get stateWaiting => 'Waiting to send';

  @override
  String get stateSending => 'Sending…';

  @override
  String get stateFailed => 'Couldn\'t sync';

  @override
  String get stateConflict => 'Changed in the office';

  @override
  String get stateHeld => 'Waiting for an earlier change';

  @override
  String stateRetryAt(String time) {
    return 'Trying again at $time';
  }

  @override
  String attemptsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String errorWithStatus(int status) {
    return 'The server said no ($status).';
  }

  @override
  String get retryAction => 'Retry';

  @override
  String get discardAction => 'Discard';

  @override
  String get discardConfirmTitle => 'Discard this?';

  @override
  String get discardConfirmBody => 'It won\'t be sent to the office. This can\'t be undone.';

  @override
  String get deleteAction => 'Delete';

  @override
  String recoveredSummary(int changes, int photos) {
    String _temp0 = intl.Intl.pluralLogic(
      changes,
      locale: localeName,
      other: '$changes changes',
      one: '1 change',
    );
    String _temp1 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos photos',
      one: '1 photo',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String recoveredNotes(String notes) {
    return 'Notes: $notes';
  }

  @override
  String get sessionPausedSync => 'Syncing is paused until you sign in again.';

  @override
  String get signOutUnsentTitle => 'Unsent work on this phone';

  @override
  String signOutUnsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes or photos haven\'t synced. Signing out deletes them.',
      one: '1 change or photo hasn\'t synced. Signing out deletes it.',
    );
    return '$_temp0';
  }

  @override
  String get signOutAnyway => 'Sign out anyway';

  @override
  String get selectJobHint => 'Choose a job to see its details.';

  @override
  String get closePane => 'Close job';

  @override
  String get openSettings => 'Open settings';

  @override
  String get photoStampTitle => 'Stamp photos';

  @override
  String get photoStampDetail => 'Add the job number, date and time to new photos.';

  @override
  String get stepWork => 'Work done';

  @override
  String get workStepHint => 'The office needs the sub job and where you did the work.';

  @override
  String get subJobLabel => 'Sub job';

  @override
  String get subJobHint => 'Choose the work you did';

  @override
  String get subJobNoOptions => 'This job type has no sub jobs.';

  @override
  String get workLocationLabel => 'Where the work was done';

  @override
  String get workLocationHint => 'e.g. Mlolongo quarry, gate 2';

  @override
  String get workLocationSuggested => 'Filled in from the job site. Change it if you worked somewhere else.';

  @override
  String get issueSubJobMissing => 'Choose the sub job';

  @override
  String get issueWorkLocationMissing => 'Enter where the work was done';

  @override
  String get issueWorkLocationTooLong => 'Shorten the location to 255 characters or fewer';

  @override
  String get technicianRecommendationLabel => 'Recommendation (optional)';

  @override
  String get technicianRecommendationHint => 'What should happen next, e.g. replace the seals within 2 weeks';

  @override
  String get reviewRecommendation => 'Recommendation';

  @override
  String get billingAmcTitle => 'Covered by AMC';

  @override
  String get billingPaidTitle => 'Paid job';

  @override
  String get billingCoverageAction => 'What’s covered';

  @override
  String get billingCoverageTitle => 'AMC coverage';

  @override
  String get billingCoverageEmpty => 'The contract lists no coverage details. Check with the office.';

  @override
  String billingContractUntil(String number, String date) {
    return 'Contract $number, until $date';
  }

  @override
  String get missingToCompleteTitle => 'Still needed to complete';

  @override
  String get roleSwitchLabel => 'Sign in as';

  @override
  String get roleTechnician => 'Technician';

  @override
  String get roleCustomer => 'Customer';

  @override
  String get loginSubtitleCustomer => 'Use your Car & General customer portal account.';

  @override
  String get loginIdentifierLabel => 'Email or customer code';

  @override
  String get loginIdentifierRequired => 'Enter your email or customer code';

  @override
  String get invalidCredentialsCustomer => 'Email, customer code or password is incorrect';

  @override
  String customerHomeGreeting(String name) {
    return 'Welcome, $name';
  }

  @override
  String get customerHomeGreetingNoName => 'Welcome';

  @override
  String get customerHomeComingSoon => 'Your equipment and service requests will appear here in the next update.';

  @override
  String customerSignedInAs(String account) {
    return 'Signed in as $account';
  }

  @override
  String get customerSignOutConfirmBody => 'You’ll need your email or customer code and password to sign back in.';

  @override
  String get forgotPasswordAction => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordBody =>
      'Enter the email on your customer portal account. We\'ll email you a link to set a new password.';

  @override
  String get forgotPasswordSend => 'Send link';

  @override
  String get forgotPasswordSending => 'Sending…';

  @override
  String get forgotPasswordSent => 'If that email has a portal account, a reset link is on its way.';

  @override
  String get navHome => 'Home';

  @override
  String get navEquipment => 'Equipment';

  @override
  String get navRequests => 'Requests';

  @override
  String get navOrderParts => 'Order parts';

  @override
  String get navProfile => 'Profile';

  @override
  String get customerOfflineTitle => 'You\'re offline';

  @override
  String get customerOfflineDetail => 'Showing what was last loaded. Connect to send requests and messages.';

  @override
  String get offlineSendDisabled => 'You\'re offline. Connect to send this.';

  @override
  String homeHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeHelloNoName => 'Hello';

  @override
  String get homeUnits => 'Units';

  @override
  String get homeOpenRequests => 'Open requests';

  @override
  String get homeOpenBreakdowns => 'Breakdowns';

  @override
  String get homeCompleted90 => 'Done in 90 days';

  @override
  String get homeFleetTitle => 'Your fleet';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeNoOpenRequests => 'No open requests. Raise one from a unit on the Equipment tab.';

  @override
  String get homeFeedbackTitle => 'Rate your last service';

  @override
  String fleetUnits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String get equipmentSearchHint => 'Search by name, serial or model';

  @override
  String get equipmentAllLines => 'All';

  @override
  String get equipmentEmpty => 'No equipment found';

  @override
  String get equipmentEmptyDetail => 'Try another search or product line.';

  @override
  String get equipmentNone => 'No equipment on your account yet';

  @override
  String amcUntil(String date) {
    return 'AMC until $date';
  }

  @override
  String get amcCovered => 'On AMC';

  @override
  String get fieldInstalled => 'Installed';

  @override
  String get unitRequestsTitle => 'Ask for help with this unit';

  @override
  String get unitHistoryTitle => 'Past requests';

  @override
  String get unitHistoryEmpty => 'No requests for this unit yet.';

  @override
  String unitOpenRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open requests',
      one: '1 open request',
    );
    return '$_temp0';
  }

  @override
  String get requestTypeLater => 'Coming to the app soon. Use the web portal or call your branch for now.';

  @override
  String get requestHelp => 'Request help';

  @override
  String get raiseUnitTitle => 'Unit';

  @override
  String get raisePickUnit => 'Choose the unit';

  @override
  String get raiseUnitRequired => 'Choose the unit you need help with.';

  @override
  String get raiseChangeUnit => 'Change';

  @override
  String get raiseTypeTitle => 'What do you need help with?';

  @override
  String get raiseNoTypes => 'Requests can\'t be raised for this unit in the app. Call your Car & General branch.';

  @override
  String get unitPickerTitle => 'Which unit?';

  @override
  String raiseTitle(String type) {
    return '$type request';
  }

  @override
  String get raiseDescriptionLabel => 'What do you need?';

  @override
  String get raiseDescriptionHint => 'Describe the problem or the work you need';

  @override
  String get raiseDescriptionRequired => 'Describe what you need';

  @override
  String get raiseDescriptionShort => 'Write at least 10 characters';

  @override
  String get raisePreferredDate => 'Preferred date (optional)';

  @override
  String get raisePickDate => 'Choose a date';

  @override
  String get raiseClearDate => 'Clear date';

  @override
  String get raiseContactName => 'On-site contact (optional)';

  @override
  String get raiseContactPhone => 'Contact phone (optional)';

  @override
  String get raisePhoneInvalid => 'Use 7 to 30 digits, spaces or + ( ) -';

  @override
  String get raiseMachineDown => 'The machine is down';

  @override
  String get raiseMachineDownHint => 'Marks the request urgent';

  @override
  String get raiseBillingTitle => 'This unit is on an AMC. How should this be billed?';

  @override
  String get raiseBillingAmc => 'Use my AMC';

  @override
  String get raiseBillingPaid => 'Paid service';

  @override
  String get raiseBillingRequired => 'Choose AMC or paid service';

  @override
  String get raiseSubmit => 'Send request';

  @override
  String get raiseSending => 'Sending…';

  @override
  String get orderLineLabel => 'Product line';

  @override
  String get orderSearchHint => 'Search parts by code or name';

  @override
  String get orderSearchMin => 'Type at least 2 characters to search';

  @override
  String get orderNoHits => 'No parts match that search';

  @override
  String get orderAdd => 'Add';

  @override
  String get orderAdded => 'Added';

  @override
  String get orderPickedTitle => 'Parts to order';

  @override
  String get orderNoneYet => 'No parts added yet. Search above, or describe what you need below.';

  @override
  String orderMaxParts(int max) {
    return 'You can order up to $max parts at a time';
  }

  @override
  String get orderNoteLabel => 'Notes';

  @override
  String get orderNoteHint => 'Anything else we should know, or the parts in words';

  @override
  String get orderNeedsSomething => 'Add parts, or describe what you need (at least 10 characters)';

  @override
  String get orderNoLines => 'No product lines are set up for ordering. Call your Car & General branch.';

  @override
  String get orderUnavailable => 'Parts can\'t be ordered in the app for your account. Call your Car & General branch.';

  @override
  String get requestsOpenTab => 'Open';

  @override
  String get requestsClosedTab => 'Closed';

  @override
  String get requestsEmptyOpen => 'No open requests';

  @override
  String get requestsEmptyClosed => 'No closed requests';

  @override
  String requestRaisedOn(String date) {
    return 'Raised $date';
  }

  @override
  String requestVisitOn(String date) {
    return 'Visit $date';
  }

  @override
  String get requestUrgent => 'Urgent';

  @override
  String get requestProgressTitle => 'Progress';

  @override
  String get requestStepSkipped => 'Not needed';

  @override
  String get requestDetailsTitle => 'Details';

  @override
  String get requestYourRequest => 'Your request';

  @override
  String get requestPreferredDate => 'Preferred date';

  @override
  String get requestVisitTime => 'Visit time';

  @override
  String get requestBilling => 'Billing';

  @override
  String get requestTechnician => 'Technician';

  @override
  String get requestTeam => 'With';

  @override
  String get requestConversationTitle => 'Conversation';

  @override
  String get requestNoMessages => 'No messages yet. Write below and our team will reply here.';

  @override
  String get requestReplyHint => 'Write a message';

  @override
  String get chatToday => 'Today';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get requestSend => 'Send';

  @override
  String get requestSending => 'Sending…';

  @override
  String get requestAttachPhoto => 'Attach a photo';

  @override
  String get requestReplyClosed => 'This request is closed. Raise a new request if you need more help.';

  @override
  String get requestMessageShort => 'Write at least 2 characters, or attach a file';

  @override
  String requestTooManyFiles(int max) {
    return 'Attach $max files at most';
  }

  @override
  String requestFileTooBig(int mb) {
    return 'Each file must be $mb MB or smaller';
  }

  @override
  String get requestMessageSent => 'Message sent.';

  @override
  String get requestQuoteWaiting => 'A quotation is waiting for you';

  @override
  String get requestProposalWaiting => 'An AMC proposal is waiting for you';

  @override
  String get requestFeedbackWaiting => 'How did we do? Your feedback helps';

  @override
  String get fileOpenFailed => 'This file can\'t be opened on this phone.';

  @override
  String fileDownloading(String name) {
    return 'Opening $name…';
  }

  @override
  String get customerAccountTitle => 'Account';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldCustomerCode => 'Customer code';

  @override
  String get fieldName => 'Name';

  @override
  String get customerSignOutAllBody => 'This signs you out on every phone and tablet, including this one.';

  @override
  String get attachAction => 'Attach a photo or file';

  @override
  String get attachDocument => 'Choose a file';

  @override
  String attachmentTypeRefused(String types) {
    return 'That file type can’t be attached. Use $types.';
  }

  @override
  String get navOrderUnits => 'Order units';

  @override
  String get unitsSameAsThis => 'Another one like this unit';

  @override
  String get unitsSearchHint => 'Search models by name or code';

  @override
  String unitsMax(int max) {
    return 'You can ask for up to $max units at a time';
  }

  @override
  String get unitsPickedTitle => 'Units you want';

  @override
  String get unitsNoneYet => 'Search above for a model, or describe what you need below.';

  @override
  String get unitsReplacesDefault => 'Adding a model from the search replaces \"another one like this unit\".';

  @override
  String get unitsNeedsSomething => 'Add a unit, or describe what you need (at least 10 characters)';

  @override
  String get amcTitle => 'Annual Maintenance Contract';

  @override
  String amcHasCurrent(String label, String date) {
    return 'This unit already has an active AMC ($label, until $date).';
  }

  @override
  String amcHasCurrentNoDate(String label) {
    return 'This unit already has an active AMC ($label).';
  }

  @override
  String get amcChangeQuestion =>
      'Do you want to change your current AMC? The new contract replaces it once it\'s signed.';

  @override
  String get amcChangeYes => 'Change my AMC';

  @override
  String get amcChangeNo => 'Keep it';

  @override
  String get amcChanging => 'Choosing a new AMC to replace the current one.';

  @override
  String get amcPackagesTitle => 'Choose a package';

  @override
  String get amcCustom => 'Custom AMC';

  @override
  String get amcCustomDetail => 'Tell us how you use the unit and what you need covered.';

  @override
  String get amcCustomHint => 'e.g. We run two shifts a day; please propose a contract';

  @override
  String get amcChooseOne => 'Choose a package or Custom AMC';

  @override
  String get amcNoPackages => 'No packages are listed for this unit. Ask for a custom AMC.';

  @override
  String get amcSubmit => 'Send AMC request';

  @override
  String get amcSalesperson => 'Salesperson';

  @override
  String get amcPackageLabel => 'Package';

  @override
  String get amcContractTitle => 'Your contract';

  @override
  String amcContractPeriod(String from, String to) {
    return '$from to $to';
  }

  @override
  String get noteLabel => 'Note (optional)';

  @override
  String get quoteConfirmTitle => 'Confirm the quotation';

  @override
  String get quoteConfirmBody => 'Confirm to go ahead with the work. Add your LPO or a note if you have one.';

  @override
  String get quoteConfirmAction => 'Confirm order';

  @override
  String get proposalAcceptTitle => 'Accept the AMC proposal';

  @override
  String get proposalAcceptBody =>
      'Upload the signed proposal. If you need changes first, reply in the conversation instead.';

  @override
  String get proposalAcceptAction => 'Send signed proposal';

  @override
  String get proposalNeedsFile => 'Attach the signed proposal';

  @override
  String get feedbackTitle => 'Rate this service';

  @override
  String get feedbackAction => 'Give feedback';

  @override
  String get feedbackRatingLabel => 'How did we do?';

  @override
  String get rating1 => 'Very poor';

  @override
  String get rating2 => 'Poor';

  @override
  String get rating3 => 'Neutral';

  @override
  String get rating4 => 'Good';

  @override
  String get rating5 => 'Very good';

  @override
  String get feedbackRatingRequired => 'Choose a rating';

  @override
  String get feedbackPhone => 'Phone number';

  @override
  String get feedbackBranch => 'Branch';

  @override
  String get feedbackClassification => 'What is it about?';

  @override
  String get feedbackChoose => 'Choose one';

  @override
  String get feedbackCompliment => 'I have a compliment';

  @override
  String get feedbackComplimentHint => 'What went well?';

  @override
  String get feedbackComplaint => 'I have a complaint';

  @override
  String get feedbackComplaintHint => 'What went wrong?';

  @override
  String get feedbackSubmit => 'Send feedback';

  @override
  String get feedbackGiven => 'Thank you, we have your feedback on this request.';

  @override
  String get feedbackOptionsFailed => 'The feedback form couldn\'t load.';

  @override
  String get requestStoppedNotice =>
      'This request was closed without the work going ahead. If you still need help, raise a new request or call your branch.';

  @override
  String get requestPartsCancelled =>
      'This request was cancelled. If you still need parts, raise a new request or call your branch.';

  @override
  String get requestUnitsCancelled =>
      'This request was cancelled. If you still need the units, raise a new request or call your branch.';

  @override
  String get requestPartsBackOrder => 'These parts are on back order. We\'ll update you here as soon as they arrive.';

  @override
  String get requestUnitsBackOrder => 'These units are on back order. We\'ll update you here as soon as they arrive.';

  @override
  String requestAmcStopped(String reason) {
    return 'This request was closed ($reason). If you\'d still like an Annual Maintenance Contract, raise a new request from the unit\'s page or call your branch.';
  }

  @override
  String get requestAmcAccepted =>
      'Thank you, we have your signed proposal. Your salesperson is finalising the contract and will confirm here when it\'s active.';

  @override
  String get requestContractHint =>
      'When this machine needs parts, a service, a repair or breakdown help, raise the request as usual and choose \"Use my AMC\".';

  @override
  String get requestRaised => 'Raised';

  @override
  String requestRaisedByOn(String date, String who) {
    return '$date by $who';
  }

  @override
  String get requestArrived => 'Arrived on site';

  @override
  String get requestCompleted => 'Completed';

  @override
  String get requestSupplied => 'Supplied';

  @override
  String get requestNotAssigned => 'Not assigned yet';

  @override
  String get requestYourComments => 'Your comments at sign-off';

  @override
  String get requestUnitHistory => 'See this unit\'s full history';

  @override
  String get unitMaintenance => 'Maintenance';

  @override
  String unitUnderAmc(String label) {
    return 'Under AMC: $label';
  }

  @override
  String unitUnderAmcUntil(String label, String date) {
    return 'Under AMC: $label, until $date';
  }

  @override
  String get unitNoAmc => 'No active AMC';

  @override
  String unitAmcRenewHint(String date) {
    return 'This unit is under an AMC until $date. Ask about renewal or an upgrade.';
  }

  @override
  String get feedbackUnavailable => 'Feedback can\'t be sent just now';

  @override
  String get feedbackUnavailableDetail =>
      'The feedback form isn\'t set up on our side yet. Please try again later, or tell your Car & General contact.';

  @override
  String get feedbackTryAgain => 'Try again';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmPasswordLabel => 'Confirm new password';

  @override
  String get pwRuleLength => 'At least 10 characters';

  @override
  String get pwRuleUpper => 'An upper-case letter';

  @override
  String get pwRuleLower => 'A lower-case letter';

  @override
  String get pwRuleNumber => 'A number';

  @override
  String get pwRuleDifferent => 'Different from your current password';

  @override
  String get pwMismatch => 'The passwords don\'t match';

  @override
  String get pwRulesNotMet => 'The new password needs everything in the list';

  @override
  String get pwChanged => 'Password changed. Other devices have been signed out.';

  @override
  String get devicesTitle => 'Signed-in devices';

  @override
  String get deviceThis => 'This device';

  @override
  String deviceLastUsed(String date) {
    return 'Last used $date';
  }

  @override
  String get deviceNotUsed => 'Not used yet';

  @override
  String deviceUntil(String date) {
    return 'Signed in until $date';
  }

  @override
  String get devicesSignOutHint =>
      'To sign out the other devices, use \"Sign out on all devices\" and then sign in again here.';

  @override
  String get devicesEmpty => 'No devices listed.';

  @override
  String get amcPeriodLabel => 'Period';
}
