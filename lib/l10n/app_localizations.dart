import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'UptimeX'**
  String get appName;

  /// No description provided for @storeTitle.
  ///
  /// In en, this message translates to:
  /// **'UptimeX by Car & General'**
  String get storeTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Keep every machine running.'**
  String get tagline;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your Car & General technician account.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in'**
  String get signingIn;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordRequired;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect'**
  String get invalidCredentials;

  /// No description provided for @loginFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in'**
  String get loginFailedTitle;

  /// No description provided for @forgotPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password? Contact your service coordinator.'**
  String get forgotPasswordHint;

  /// No description provided for @sessionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Your session expired'**
  String get sessionExpiredTitle;

  /// No description provided for @sessionExpiredDetail.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep syncing. Unsent work stays on this phone.'**
  String get sessionExpiredDetail;

  /// No description provided for @signedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed out'**
  String get signedOutTitle;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your signal and try again.'**
  String get errorNoConnection;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to answer. Try again.'**
  String get errorTimeout;

  /// No description provided for @errorBadCertificate.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make a secure connection to the server.'**
  String get errorBadCertificate;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This changed in the office. Refresh to see the latest.'**
  String get errorConflict;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Try again in a moment.'**
  String get errorServer;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields.'**
  String get errorValidation;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingEvening(String name);

  /// No description provided for @greetingMorningNoName.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorningNoName;

  /// No description provided for @greetingAfternoonNoName.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoonNoName;

  /// No description provided for @greetingEveningNoName.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEveningNoName;

  /// No description provided for @profileStaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Showing saved details'**
  String get profileStaleTitle;

  /// No description provided for @profileStaleDetail.
  ///
  /// In en, this message translates to:
  /// **'Your profile will refresh when you have signal.'**
  String get profileStaleDetail;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out on all devices'**
  String get signOutAll;

  /// No description provided for @signOutAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out on all devices?'**
  String get signOutAllConfirmTitle;

  /// No description provided for @signOutAllConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This signs you out on every phone and tablet, including this one.'**
  String get signOutAllConfirmBody;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need your email and password to sign back in.'**
  String get signOutConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @environment.
  ///
  /// In en, this message translates to:
  /// **'Environment: {name}'**
  String environment(String name);

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get navJobs;

  /// No description provided for @statToDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get statToDo;

  /// No description provided for @statInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statInProgress;

  /// No description provided for @statPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statPaused;

  /// No description provided for @completedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No jobs completed this month} =1{1 job completed this month} other{{count} jobs completed this month}}'**
  String completedThisMonth(int count);

  /// No description provided for @dayProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workload'**
  String get dayProgressLabel;

  /// No description provided for @currentJob.
  ///
  /// In en, this message translates to:
  /// **'Current job'**
  String get currentJob;

  /// No description provided for @nextJob.
  ///
  /// In en, this message translates to:
  /// **'Next job'**
  String get nextJob;

  /// No description provided for @upNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get upNext;

  /// No description provided for @noActiveJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'No jobs assigned'**
  String get noActiveJobsTitle;

  /// No description provided for @noActiveJobsDetail.
  ///
  /// In en, this message translates to:
  /// **'New jobs from the office will appear here. Pull down to refresh.'**
  String get noActiveJobsDetail;

  /// No description provided for @openJob.
  ///
  /// In en, this message translates to:
  /// **'Open job'**
  String get openJob;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get navigate;

  /// No description provided for @callCustomer.
  ///
  /// In en, this message translates to:
  /// **'Call customer'**
  String get callCustomer;

  /// No description provided for @couldNotOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open maps on this phone.'**
  String get couldNotOpenMaps;

  /// No description provided for @couldNotStartCall.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start a call on this phone.'**
  String get couldNotStartCall;

  /// No description provided for @scheduleToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get scheduleToday;

  /// No description provided for @scheduleTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get scheduleTomorrow;

  /// No description provided for @scheduleOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {date}'**
  String scheduleOverdue(String date);

  /// No description provided for @scheduleUnscheduled.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled'**
  String get scheduleUnscheduled;

  /// No description provided for @scheduleWithTime.
  ///
  /// In en, this message translates to:
  /// **'{day} · {time}'**
  String scheduleWithTime(String day, String time);

  /// No description provided for @statusDispatched.
  ///
  /// In en, this message translates to:
  /// **'Dispatched'**
  String get statusDispatched;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get statusInvoiced;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get statusUnknown;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get priorityNormal;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgent;

  /// No description provided for @priorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority: {priority}'**
  String priorityLabel(String priority);

  /// No description provided for @jobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get jobsTitle;

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tabActive;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @noHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No completed jobs yet'**
  String get noHistoryTitle;

  /// No description provided for @noHistoryDetail.
  ///
  /// In en, this message translates to:
  /// **'Jobs you finish will be listed here.'**
  String get noHistoryDetail;

  /// No description provided for @loadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more jobs.'**
  String get loadMoreFailed;

  /// No description provided for @loadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load'**
  String get loadFailedTitle;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job {number}'**
  String jobTitle(String number);

  /// No description provided for @stepAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get stepAssigned;

  /// No description provided for @stepWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get stepWorking;

  /// No description provided for @stepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stepDone;

  /// No description provided for @readOnlyCompleted.
  ///
  /// In en, this message translates to:
  /// **'This job is completed. It can\'t be changed.'**
  String get readOnlyCompleted;

  /// No description provided for @readOnlyCancelled.
  ///
  /// In en, this message translates to:
  /// **'The office cancelled this job. It can\'t be changed.'**
  String get readOnlyCancelled;

  /// No description provided for @pausedBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Paused: {reason}'**
  String pausedBannerTitle(String reason);

  /// No description provided for @pausedNoReason.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get pausedNoReason;

  /// No description provided for @pausedSince.
  ///
  /// In en, this message translates to:
  /// **'Since {time}'**
  String pausedSince(String time);

  /// No description provided for @sectionProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem reported'**
  String get sectionProblem;

  /// No description provided for @sectionCustomerSite.
  ///
  /// In en, this message translates to:
  /// **'Customer and site'**
  String get sectionCustomerSite;

  /// No description provided for @sectionSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get sectionSchedule;

  /// No description provided for @sectionEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get sectionEquipment;

  /// No description provided for @sectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sectionNotes;

  /// No description provided for @sectionParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get sectionParts;

  /// No description provided for @sectionPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get sectionPhotos;

  /// No description provided for @sectionTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get sectionTime;

  /// No description provided for @sectionActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get sectionActivity;

  /// No description provided for @fieldCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get fieldCustomer;

  /// No description provided for @fieldCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get fieldCompany;

  /// No description provided for @fieldContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get fieldContact;

  /// No description provided for @fieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get fieldPhone;

  /// No description provided for @fieldSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get fieldSite;

  /// No description provided for @fieldAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get fieldAddress;

  /// No description provided for @fieldTown.
  ///
  /// In en, this message translates to:
  /// **'Town'**
  String get fieldTown;

  /// No description provided for @fieldSiteNotes.
  ///
  /// In en, this message translates to:
  /// **'Site notes'**
  String get fieldSiteNotes;

  /// No description provided for @fieldScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get fieldScheduled;

  /// No description provided for @fieldRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get fieldRequested;

  /// No description provided for @fieldExpectedDuration.
  ///
  /// In en, this message translates to:
  /// **'Expected duration'**
  String get fieldExpectedDuration;

  /// No description provided for @fieldType.
  ///
  /// In en, this message translates to:
  /// **'Job type'**
  String get fieldType;

  /// No description provided for @fieldEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get fieldEquipment;

  /// No description provided for @fieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get fieldModel;

  /// No description provided for @fieldManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get fieldManufacturer;

  /// No description provided for @fieldSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get fieldSerial;

  /// No description provided for @fieldProductLine.
  ///
  /// In en, this message translates to:
  /// **'Product line'**
  String get fieldProductLine;

  /// No description provided for @fieldTechnicianNotes.
  ///
  /// In en, this message translates to:
  /// **'Technician notes'**
  String get fieldTechnicianNotes;

  /// No description provided for @fieldCustomerComments.
  ///
  /// In en, this message translates to:
  /// **'Customer comments'**
  String get fieldCustomerComments;

  /// No description provided for @fieldDispatched.
  ///
  /// In en, this message translates to:
  /// **'Dispatched'**
  String get fieldDispatched;

  /// No description provided for @fieldArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get fieldArrived;

  /// No description provided for @fieldStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get fieldStarted;

  /// No description provided for @fieldPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get fieldPaused;

  /// No description provided for @fieldCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get fieldCompleted;

  /// No description provided for @fieldTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get fieldTravel;

  /// No description provided for @fieldWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get fieldWork;

  /// No description provided for @fieldBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get fieldBreak;

  /// No description provided for @partsNone.
  ///
  /// In en, this message translates to:
  /// **'No parts added yet.'**
  String get partsNone;

  /// No description provided for @partsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part} other{{count} parts}}'**
  String partsCount(int count);

  /// No description provided for @partsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {amount}'**
  String partsTotal(String amount);

  /// No description provided for @photosNone.
  ///
  /// In en, this message translates to:
  /// **'No photos yet.'**
  String get photosNone;

  /// No description provided for @photosCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String photosCount(int count);

  /// No description provided for @signatureRequiredNote.
  ///
  /// In en, this message translates to:
  /// **'A customer signature is needed to complete this job.'**
  String get signatureRequiredNote;

  /// No description provided for @signatureCaptured.
  ///
  /// In en, this message translates to:
  /// **'Customer signature captured.'**
  String get signatureCaptured;

  /// No description provided for @timeNone.
  ///
  /// In en, this message translates to:
  /// **'No time recorded yet.'**
  String get timeNone;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @hoursMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String hoursMinutesShort(int hours, int minutes);

  /// No description provided for @byPerson.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String byPerson(String name);

  /// No description provided for @startJob.
  ///
  /// In en, this message translates to:
  /// **'Start job'**
  String get startJob;

  /// No description provided for @pauseJob.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseJob;

  /// No description provided for @resumeJob.
  ///
  /// In en, this message translates to:
  /// **'Resume job'**
  String get resumeJob;

  /// No description provided for @completeJob.
  ///
  /// In en, this message translates to:
  /// **'Complete job'**
  String get completeJob;

  /// No description provided for @startingJob.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get startingJob;

  /// No description provided for @pausingJob.
  ///
  /// In en, this message translates to:
  /// **'Pausing…'**
  String get pausingJob;

  /// No description provided for @resumingJob.
  ///
  /// In en, this message translates to:
  /// **'Resuming…'**
  String get resumingJob;

  /// No description provided for @jobStarted.
  ///
  /// In en, this message translates to:
  /// **'Job started. The work timer is running.'**
  String get jobStarted;

  /// No description provided for @jobPaused.
  ///
  /// In en, this message translates to:
  /// **'Job paused. The work timer has stopped.'**
  String get jobPaused;

  /// No description provided for @jobResumed.
  ///
  /// In en, this message translates to:
  /// **'Job resumed. The work timer is running.'**
  String get jobResumed;

  /// No description provided for @workTime.
  ///
  /// In en, this message translates to:
  /// **'Work time'**
  String get workTime;

  /// No description provided for @workTimeRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get workTimeRunning;

  /// No description provided for @workTimeStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get workTimeStopped;

  /// No description provided for @workTimeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Work time: {duration}, {state}'**
  String workTimeSemantics(String duration, String state);

  /// No description provided for @timerStoppedAt.
  ///
  /// In en, this message translates to:
  /// **'Timer stopped at {duration}.'**
  String timerStoppedAt(String duration);

  /// No description provided for @pauseSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you pausing?'**
  String get pauseSheetTitle;

  /// No description provided for @pauseSheetDetail.
  ///
  /// In en, this message translates to:
  /// **'The office sees this reason. The work timer stops until you resume.'**
  String get pauseSheetDetail;

  /// No description provided for @pauseReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get pauseReasonLabel;

  /// No description provided for @pauseReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason to pause.'**
  String get pauseReasonRequired;

  /// No description provided for @reasonWaitingParts.
  ///
  /// In en, this message translates to:
  /// **'Waiting for parts'**
  String get reasonWaitingParts;

  /// No description provided for @reasonWaitingCustomer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for customer'**
  String get reasonWaitingCustomer;

  /// No description provided for @reasonBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get reasonBreak;

  /// No description provided for @reasonEndOfDay.
  ///
  /// In en, this message translates to:
  /// **'End of working day'**
  String get reasonEndOfDay;

  /// No description provided for @otherJobInProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Another job is in progress'**
  String get otherJobInProgressTitle;

  /// No description provided for @otherJobInProgressDetail.
  ///
  /// In en, this message translates to:
  /// **'{number} is in progress. Pause or complete it first: you can work on one job at a time.'**
  String otherJobInProgressDetail(String number);

  /// No description provided for @openOtherJob.
  ///
  /// In en, this message translates to:
  /// **'Open {number}'**
  String openOtherJob(String number);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @otherDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for another day'**
  String get otherDayTitle;

  /// No description provided for @otherDayDetail.
  ///
  /// In en, this message translates to:
  /// **'This job is scheduled for {date}. Start it anyway?'**
  String otherDayDetail(String date);

  /// No description provided for @startAnyway.
  ///
  /// In en, this message translates to:
  /// **'Start anyway'**
  String get startAnyway;

  /// No description provided for @addPart.
  ///
  /// In en, this message translates to:
  /// **'Add part'**
  String get addPart;

  /// No description provided for @addPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a part'**
  String get addPartTitle;

  /// No description provided for @partsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Part name or code'**
  String get partsSearchHint;

  /// No description provided for @partsSearchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 letters of a part name or code.'**
  String get partsSearchPrompt;

  /// No description provided for @partsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No parts match “{query}”.'**
  String partsNoResults(String query);

  /// No description provided for @partsProductLine.
  ///
  /// In en, this message translates to:
  /// **'{productLine} parts'**
  String partsProductLine(String productLine);

  /// No description provided for @priceOnRequest.
  ///
  /// In en, this message translates to:
  /// **'Price on request'**
  String get priceOnRequest;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String inStock(String count);

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @quantityValue.
  ///
  /// In en, this message translates to:
  /// **'Qty {quantity}'**
  String quantityValue(String quantity);

  /// No description provided for @decreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get decreaseQuantity;

  /// No description provided for @increaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get increaseQuantity;

  /// No description provided for @stockWarning.
  ///
  /// In en, this message translates to:
  /// **'Only {count} in stock. The office will check the quantity.'**
  String stockWarning(String count);

  /// No description provided for @addToJob.
  ///
  /// In en, this message translates to:
  /// **'Add to job'**
  String get addToJob;

  /// No description provided for @addingPart.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get addingPart;

  /// No description provided for @partAdded.
  ///
  /// In en, this message translates to:
  /// **'Part added.'**
  String get partAdded;

  /// No description provided for @removePart.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removePart(String name);

  /// No description provided for @removePartConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this part?'**
  String get removePartConfirmTitle;

  /// No description provided for @removePartConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be taken off this job.'**
  String removePartConfirmBody(String name);

  /// No description provided for @removeAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// No description provided for @partRemoved.
  ///
  /// In en, this message translates to:
  /// **'Part removed.'**
  String get partRemoved;

  /// No description provided for @unnamedPart.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get unnamedPart;

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @photoCaptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Caption (optional)'**
  String get photoCaptionLabel;

  /// No description provided for @photoCaptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Worn belt before replacement'**
  String get photoCaptionHint;

  /// No description provided for @uploadPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Upload 1 photo} other{Upload {count} photos}}'**
  String uploadPhotos(int count);

  /// No description provided for @photosUploaded.
  ///
  /// In en, this message translates to:
  /// **'Photos uploaded.'**
  String get photosUploaded;

  /// No description provided for @cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Turn it on in your phone\'s settings.'**
  String get cameraDenied;

  /// No description provided for @galleryDenied.
  ///
  /// In en, this message translates to:
  /// **'Photo access is off. Turn it on in your phone\'s settings.'**
  String get galleryDenied;

  /// No description provided for @photoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this photo.'**
  String get photoLoadFailed;

  /// No description provided for @photoOf.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {count}'**
  String photoOf(int index, int count);

  /// No description provided for @removeFromSelection.
  ///
  /// In en, this message translates to:
  /// **'Remove from selection'**
  String get removeFromSelection;

  /// No description provided for @openPhoto.
  ///
  /// In en, this message translates to:
  /// **'Open photo {index}'**
  String openPhoto(int index);

  /// No description provided for @sectionSignature.
  ///
  /// In en, this message translates to:
  /// **'Customer signature'**
  String get sectionSignature;

  /// No description provided for @captureSignature.
  ///
  /// In en, this message translates to:
  /// **'Capture signature'**
  String get captureSignature;

  /// No description provided for @signAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign again'**
  String get signAgain;

  /// No description provided for @signatureInstruction.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer to sign inside the box.'**
  String get signatureInstruction;

  /// No description provided for @signatureAreaSemantics.
  ///
  /// In en, this message translates to:
  /// **'Signature area. Draw with a finger.'**
  String get signatureAreaSemantics;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @clearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAction;

  /// No description provided for @saveSignature.
  ///
  /// In en, this message translates to:
  /// **'Save signature'**
  String get saveSignature;

  /// No description provided for @signatureTooShort.
  ///
  /// In en, this message translates to:
  /// **'Draw a full signature to save.'**
  String get signatureTooShort;

  /// No description provided for @signatureSavedLocal.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It\'s sent when you complete the job.'**
  String get signatureSavedLocal;

  /// No description provided for @signatureSaved.
  ///
  /// In en, this message translates to:
  /// **'Signature saved.'**
  String get signatureSaved;

  /// No description provided for @deleteSignature.
  ///
  /// In en, this message translates to:
  /// **'Delete signature'**
  String get deleteSignature;

  /// No description provided for @deleteSignatureConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the customer\'s signature?'**
  String get deleteSignatureConfirmTitle;

  /// No description provided for @deleteSignatureConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The customer will need to sign again before you can complete the job.'**
  String get deleteSignatureConfirmBody;

  /// No description provided for @discardSignatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this signature?'**
  String get discardSignatureTitle;

  /// No description provided for @discardSignatureBody.
  ///
  /// In en, this message translates to:
  /// **'The customer\'s signature hasn\'t been saved yet.'**
  String get discardSignatureBody;

  /// No description provided for @keepSigning.
  ///
  /// In en, this message translates to:
  /// **'Keep signing'**
  String get keepSigning;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesBody.
  ///
  /// In en, this message translates to:
  /// **'What you\'ve entered here hasn\'t been sent and will be lost.'**
  String get discardChangesBody;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @signatureLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the signature.'**
  String get signatureLoadFailed;

  /// No description provided for @signedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by {name}'**
  String signedBy(String name);

  /// No description provided for @completeTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete job'**
  String get completeTitle;

  /// No description provided for @stepCounter.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total} · {name}'**
  String stepCounter(int current, int total, String name);

  /// No description provided for @stepChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get stepChecklist;

  /// No description provided for @stepParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get stepParts;

  /// No description provided for @stepPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get stepPhotos;

  /// No description provided for @stepNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes and time'**
  String get stepNotes;

  /// No description provided for @stepSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get stepSignature;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stepReview;

  /// No description provided for @nextAction.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextAction;

  /// No description provided for @backAction.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backAction;

  /// No description provided for @submitCompletion.
  ///
  /// In en, this message translates to:
  /// **'Submit and complete'**
  String get submitCompletion;

  /// No description provided for @submittingCompletion.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get submittingCompletion;

  /// No description provided for @draftSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving draft…'**
  String get draftSaving;

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get draftSaved;

  /// No description provided for @draftNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet. It\'s kept on this phone.'**
  String get draftNotSaved;

  /// No description provided for @partsStepHint.
  ///
  /// In en, this message translates to:
  /// **'Parts are added to the job straight away.'**
  String get partsStepHint;

  /// No description provided for @photosStepHint.
  ///
  /// In en, this message translates to:
  /// **'Photos upload to the job straight away.'**
  String get photosStepHint;

  /// No description provided for @technicianNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Work done'**
  String get technicianNotesLabel;

  /// No description provided for @technicianNotesHint.
  ///
  /// In en, this message translates to:
  /// **'What you found and what you did'**
  String get technicianNotesHint;

  /// No description provided for @customerCommentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer comments (optional)'**
  String get customerCommentsLabel;

  /// No description provided for @travelMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get travelMinutesLabel;

  /// No description provided for @workMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get workMinutesLabel;

  /// No description provided for @breakMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Breaks'**
  String get breakMinutesLabel;

  /// No description provided for @minutesSuffix.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesSuffix;

  /// No description provided for @timeHeading.
  ///
  /// In en, this message translates to:
  /// **'Time spent (minutes)'**
  String get timeHeading;

  /// No description provided for @timePrefilledNote.
  ///
  /// In en, this message translates to:
  /// **'Work and break time come from the job timer. Change them if needed.'**
  String get timePrefilledNote;

  /// No description provided for @minutesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter whole minutes, from 0 up to a week.'**
  String get minutesInvalid;

  /// No description provided for @notesRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe the work done.'**
  String get notesRequired;

  /// No description provided for @workRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the work time.'**
  String get workRequired;

  /// No description provided for @answerRequired.
  ///
  /// In en, this message translates to:
  /// **'Answer this question.'**
  String get answerRequired;

  /// No description provided for @requiredSuffix.
  ///
  /// In en, this message translates to:
  /// **'(required)'**
  String get requiredSuffix;

  /// No description provided for @fieldUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This question can\'t be answered in the app yet.'**
  String get fieldUnsupported;

  /// No description provided for @choosePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose…'**
  String get choosePlaceholder;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @signatureOptionalNote.
  ///
  /// In en, this message translates to:
  /// **'This job doesn\'t need a signature, but you can add one.'**
  String get signatureOptionalNote;

  /// No description provided for @reviewIssuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fix before submitting'**
  String get reviewIssuesTitle;

  /// No description provided for @reviewReady.
  ///
  /// In en, this message translates to:
  /// **'Everything needed is filled in.'**
  String get reviewReady;

  /// No description provided for @fixAction.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get fixAction;

  /// No description provided for @issueRequiredAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer “{question}”'**
  String issueRequiredAnswer(String question);

  /// No description provided for @issueNotesMissing.
  ///
  /// In en, this message translates to:
  /// **'Add notes on the work done'**
  String get issueNotesMissing;

  /// No description provided for @issueWorkMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the work time'**
  String get issueWorkMissing;

  /// No description provided for @issueMinutesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the time values'**
  String get issueMinutesInvalid;

  /// No description provided for @issueSignatureMissing.
  ///
  /// In en, this message translates to:
  /// **'Get the customer\'s signature'**
  String get issueSignatureMissing;

  /// No description provided for @reviewAnswers.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} questions answered'**
  String reviewAnswers(int answered, int total);

  /// No description provided for @reviewTime.
  ///
  /// In en, this message translates to:
  /// **'Travel {travel} · Work {work} · Breaks {breaks}'**
  String reviewTime(String travel, String work, String breaks);

  /// No description provided for @reviewNoTime.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get reviewNoTime;

  /// No description provided for @reviewSignatureReady.
  ///
  /// In en, this message translates to:
  /// **'Signature captured'**
  String get reviewSignatureReady;

  /// No description provided for @reviewSignatureNone.
  ///
  /// In en, this message translates to:
  /// **'No signature'**
  String get reviewSignatureNone;

  /// No description provided for @largeTotalTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the time'**
  String get largeTotalTitle;

  /// No description provided for @largeTotalBody.
  ///
  /// In en, this message translates to:
  /// **'That\'s {duration} in total. Submit anyway?'**
  String largeTotalBody(String duration);

  /// No description provided for @submitAnyway.
  ///
  /// In en, this message translates to:
  /// **'Submit anyway'**
  String get submitAnyway;

  /// No description provided for @jobCompleted.
  ///
  /// In en, this message translates to:
  /// **'Job completed.'**
  String get jobCompleted;

  /// No description provided for @reportKeptOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Your report is kept on this phone.'**
  String get reportKeptOnPhone;

  /// No description provided for @completeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This job can\'t be completed right now. Resume it first if it\'s paused.'**
  String get completeNotAllowed;

  /// No description provided for @savedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It syncs when you have signal.'**
  String get savedOnPhone;

  /// No description provided for @completedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. The job completes when you have signal.'**
  String get completedOffline;

  /// No description provided for @photosQueued.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. The photos upload when you have signal.'**
  String get photosQueued;

  /// No description provided for @photosWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo on this phone} other{{count} photos on this phone}}'**
  String photosWaiting(int count);

  /// No description provided for @photoStateWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get photoStateWaiting;

  /// No description provided for @photoStateUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get photoStateUploading;

  /// No description provided for @photoStateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload'**
  String get photoStateFailed;

  /// No description provided for @photoStateMissing.
  ///
  /// In en, this message translates to:
  /// **'File missing'**
  String get photoStateMissing;

  /// No description provided for @reviewAction.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewAction;

  /// No description provided for @bannerOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get bannerOfflineTitle;

  /// No description provided for @bannerOfflineDetail.
  ///
  /// In en, this message translates to:
  /// **'Changes are saved on this phone and will sync later.'**
  String get bannerOfflineDetail;

  /// No description provided for @bannerSyncingTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Syncing 1 change…} other{Syncing {count} changes…}}'**
  String bannerSyncingTitle(int count);

  /// No description provided for @bannerPendingUploadsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo waiting to upload} other{{count} photos waiting to upload}}'**
  String bannerPendingUploadsTitle(int count);

  /// No description provided for @bannerPendingUploadsDetail.
  ///
  /// In en, this message translates to:
  /// **'They\'ll send when you have signal.'**
  String get bannerPendingUploadsDetail;

  /// No description provided for @bannerFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change couldn\'t sync} other{{count} changes couldn\'t sync}}'**
  String bannerFailedTitle(int count);

  /// No description provided for @bannerFailedDetail.
  ///
  /// In en, this message translates to:
  /// **'{what}. Your work is still saved here.'**
  String bannerFailedDetail(String what);

  /// No description provided for @bannerConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'The office changed job {job}'**
  String bannerConflictTitle(String job);

  /// No description provided for @bannerConflictDetail.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have 1 unsent change for it.} other{You have {count} unsent changes for it.}}'**
  String bannerConflictDetail(int count);

  /// No description provided for @keepMyWork.
  ///
  /// In en, this message translates to:
  /// **'Keep my work'**
  String get keepMyWork;

  /// No description provided for @useOfficeVersion.
  ///
  /// In en, this message translates to:
  /// **'Use office version'**
  String get useOfficeVersion;

  /// No description provided for @bannerSyncedTitle.
  ///
  /// In en, this message translates to:
  /// **'All changes synced'**
  String get bannerSyncedTitle;

  /// No description provided for @conflictKeptMine.
  ///
  /// In en, this message translates to:
  /// **'Your work is kept on this phone under Sync > Recovered work.'**
  String get conflictKeptMine;

  /// No description provided for @conflictUsedOffice.
  ///
  /// In en, this message translates to:
  /// **'Showing the office version. A copy of your work is under Sync > Recovered work.'**
  String get conflictUsedOffice;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get syncChanges;

  /// No description provided for @syncPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get syncPhotos;

  /// No description provided for @syncRecovered.
  ///
  /// In en, this message translates to:
  /// **'Recovered work'**
  String get syncRecovered;

  /// No description provided for @syncRecoveredHint.
  ///
  /// In en, this message translates to:
  /// **'Kept after a conflict so no work is lost. Copy what you need, then delete it.'**
  String get syncRecoveredHint;

  /// No description provided for @syncNothing.
  ///
  /// In en, this message translates to:
  /// **'Everything is synced.'**
  String get syncNothing;

  /// No description provided for @syncWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing waiting} =1{1 item waiting} other{{count} items waiting}}'**
  String syncWaitingCount(int count);

  /// No description provided for @mutStart.
  ///
  /// In en, this message translates to:
  /// **'Start job'**
  String get mutStart;

  /// No description provided for @mutPause.
  ///
  /// In en, this message translates to:
  /// **'Pause: {reason}'**
  String mutPause(String reason);

  /// No description provided for @mutResume.
  ///
  /// In en, this message translates to:
  /// **'Resume job'**
  String get mutResume;

  /// No description provided for @mutSaveReport.
  ///
  /// In en, this message translates to:
  /// **'Save report'**
  String get mutSaveReport;

  /// No description provided for @mutAddPart.
  ///
  /// In en, this message translates to:
  /// **'Add part {name} × {quantity}'**
  String mutAddPart(String name, String quantity);

  /// No description provided for @mutRemovePart.
  ///
  /// In en, this message translates to:
  /// **'Remove part {name}'**
  String mutRemovePart(String name);

  /// No description provided for @mutComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete job'**
  String get mutComplete;

  /// No description provided for @mutPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get mutPhoto;

  /// No description provided for @jobRef.
  ///
  /// In en, this message translates to:
  /// **'Job {job}'**
  String jobRef(String job);

  /// No description provided for @stateWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get stateWaiting;

  /// No description provided for @stateSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get stateSending;

  /// No description provided for @stateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync'**
  String get stateFailed;

  /// No description provided for @stateConflict.
  ///
  /// In en, this message translates to:
  /// **'Changed in the office'**
  String get stateConflict;

  /// No description provided for @stateHeld.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an earlier change'**
  String get stateHeld;

  /// No description provided for @stateRetryAt.
  ///
  /// In en, this message translates to:
  /// **'Trying again at {time}'**
  String stateRetryAt(String time);

  /// No description provided for @attemptsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attempt} other{{count} attempts}}'**
  String attemptsCount(int count);

  /// No description provided for @errorWithStatus.
  ///
  /// In en, this message translates to:
  /// **'The server said no ({status}).'**
  String errorWithStatus(int status);

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @discardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardAction;

  /// No description provided for @discardConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this?'**
  String get discardConfirmTitle;

  /// No description provided for @discardConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It won\'t be sent to the office. This can\'t be undone.'**
  String get discardConfirmBody;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @recoveredSummary.
  ///
  /// In en, this message translates to:
  /// **'{changes, plural, =1{1 change} other{{changes} changes}}, {photos, plural, =1{1 photo} other{{photos} photos}}'**
  String recoveredSummary(int changes, int photos);

  /// No description provided for @recoveredNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes: {notes}'**
  String recoveredNotes(String notes);

  /// No description provided for @sessionPausedSync.
  ///
  /// In en, this message translates to:
  /// **'Syncing is paused until you sign in again.'**
  String get sessionPausedSync;

  /// No description provided for @signOutUnsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsent work on this phone'**
  String get signOutUnsentTitle;

  /// No description provided for @signOutUnsentBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change or photo hasn\'t synced. Signing out deletes it.} other{{count} changes or photos haven\'t synced. Signing out deletes them.}}'**
  String signOutUnsentBody(int count);

  /// No description provided for @signOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out anyway'**
  String get signOutAnyway;

  /// No description provided for @selectJobHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a job to see its details.'**
  String get selectJobHint;

  /// No description provided for @closePane.
  ///
  /// In en, this message translates to:
  /// **'Close job'**
  String get closePane;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @photoStampTitle.
  ///
  /// In en, this message translates to:
  /// **'Stamp photos'**
  String get photoStampTitle;

  /// No description provided for @photoStampDetail.
  ///
  /// In en, this message translates to:
  /// **'Add the job number, date and time to new photos.'**
  String get photoStampDetail;

  /// No description provided for @stepWork.
  ///
  /// In en, this message translates to:
  /// **'Work done'**
  String get stepWork;

  /// No description provided for @workStepHint.
  ///
  /// In en, this message translates to:
  /// **'The office needs the sub job and where you did the work.'**
  String get workStepHint;

  /// No description provided for @subJobLabel.
  ///
  /// In en, this message translates to:
  /// **'Sub job'**
  String get subJobLabel;

  /// No description provided for @subJobHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the work you did'**
  String get subJobHint;

  /// No description provided for @subJobNoOptions.
  ///
  /// In en, this message translates to:
  /// **'This job type has no sub jobs.'**
  String get subJobNoOptions;

  /// No description provided for @workLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Where the work was done'**
  String get workLocationLabel;

  /// No description provided for @workLocationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mlolongo quarry, gate 2'**
  String get workLocationHint;

  /// No description provided for @workLocationSuggested.
  ///
  /// In en, this message translates to:
  /// **'Filled in from the job site. Change it if you worked somewhere else.'**
  String get workLocationSuggested;

  /// No description provided for @issueSubJobMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the sub job'**
  String get issueSubJobMissing;

  /// No description provided for @issueWorkLocationMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter where the work was done'**
  String get issueWorkLocationMissing;

  /// No description provided for @issueWorkLocationTooLong.
  ///
  /// In en, this message translates to:
  /// **'Shorten the location to 255 characters or fewer'**
  String get issueWorkLocationTooLong;

  /// No description provided for @technicianRecommendationLabel.
  ///
  /// In en, this message translates to:
  /// **'Recommendation (optional)'**
  String get technicianRecommendationLabel;

  /// No description provided for @technicianRecommendationHint.
  ///
  /// In en, this message translates to:
  /// **'What should happen next, e.g. replace the seals within 2 weeks'**
  String get technicianRecommendationHint;

  /// No description provided for @reviewRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Recommendation'**
  String get reviewRecommendation;

  /// No description provided for @billingAmcTitle.
  ///
  /// In en, this message translates to:
  /// **'Covered by AMC'**
  String get billingAmcTitle;

  /// No description provided for @billingPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid job'**
  String get billingPaidTitle;

  /// No description provided for @billingCoverageAction.
  ///
  /// In en, this message translates to:
  /// **'What’s covered'**
  String get billingCoverageAction;

  /// No description provided for @billingCoverageTitle.
  ///
  /// In en, this message translates to:
  /// **'AMC coverage'**
  String get billingCoverageTitle;

  /// No description provided for @billingCoverageEmpty.
  ///
  /// In en, this message translates to:
  /// **'The contract lists no coverage details. Check with the office.'**
  String get billingCoverageEmpty;

  /// No description provided for @billingContractUntil.
  ///
  /// In en, this message translates to:
  /// **'Contract {number}, until {date}'**
  String billingContractUntil(String number, String date);

  /// No description provided for @missingToCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Still needed to complete'**
  String get missingToCompleteTitle;

  /// No description provided for @roleSwitchLabel.
  ///
  /// In en, this message translates to:
  /// **'Sign in as'**
  String get roleSwitchLabel;

  /// No description provided for @roleTechnician.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get roleTechnician;

  /// No description provided for @roleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get roleCustomer;

  /// No description provided for @loginSubtitleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Use your Car & General customer portal account.'**
  String get loginSubtitleCustomer;

  /// No description provided for @loginIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or customer code'**
  String get loginIdentifierLabel;

  /// No description provided for @loginIdentifierRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or customer code'**
  String get loginIdentifierRequired;

  /// No description provided for @invalidCredentialsCustomer.
  ///
  /// In en, this message translates to:
  /// **'Email, customer code or password is incorrect'**
  String get invalidCredentialsCustomer;

  /// No description provided for @customerHomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String customerHomeGreeting(String name);

  /// No description provided for @customerHomeGreetingNoName.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get customerHomeGreetingNoName;

  /// No description provided for @customerHomeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Your equipment and service requests will appear here in the next update.'**
  String get customerHomeComingSoon;

  /// No description provided for @customerSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {account}'**
  String customerSignedInAs(String account);

  /// No description provided for @customerSignOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You’ll need your email or customer code and password to sign back in.'**
  String get customerSignOutConfirmBody;

  /// No description provided for @forgotPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordAction;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the email on your customer portal account. We\'ll email you a link to set a new password.'**
  String get forgotPasswordBody;

  /// No description provided for @forgotPasswordSend.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get forgotPasswordSend;

  /// No description provided for @forgotPasswordSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get forgotPasswordSending;

  /// No description provided for @forgotPasswordSent.
  ///
  /// In en, this message translates to:
  /// **'If that email has a portal account, a reset link is on its way.'**
  String get forgotPasswordSent;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get navEquipment;

  /// No description provided for @navRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

  /// No description provided for @navOrderParts.
  ///
  /// In en, this message translates to:
  /// **'Order parts'**
  String get navOrderParts;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @customerOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get customerOfflineTitle;

  /// No description provided for @customerOfflineDetail.
  ///
  /// In en, this message translates to:
  /// **'Showing what was last loaded. Connect to send requests and messages.'**
  String get customerOfflineDetail;

  /// No description provided for @offlineSendDisabled.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Connect to send this.'**
  String get offlineSendDisabled;

  /// No description provided for @homeHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeHello(String name);

  /// No description provided for @homeHelloNoName.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get homeHelloNoName;

  /// No description provided for @homeUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get homeUnits;

  /// No description provided for @homeOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'Open requests'**
  String get homeOpenRequests;

  /// No description provided for @homeOpenBreakdowns.
  ///
  /// In en, this message translates to:
  /// **'Breakdowns'**
  String get homeOpenBreakdowns;

  /// No description provided for @homeCompleted90.
  ///
  /// In en, this message translates to:
  /// **'Done in 90 days'**
  String get homeCompleted90;

  /// No description provided for @homeFleetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your fleet'**
  String get homeFleetTitle;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeNoOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'No open requests. Raise one from a unit on the Equipment tab.'**
  String get homeNoOpenRequests;

  /// No description provided for @homeFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your last service'**
  String get homeFeedbackTitle;

  /// No description provided for @fleetUnits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unit} other{{count} units}}'**
  String fleetUnits(int count);

  /// No description provided for @equipmentSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, serial or model'**
  String get equipmentSearchHint;

  /// No description provided for @equipmentAllLines.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get equipmentAllLines;

  /// No description provided for @equipmentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No equipment found'**
  String get equipmentEmpty;

  /// No description provided for @equipmentEmptyDetail.
  ///
  /// In en, this message translates to:
  /// **'Try another search or product line.'**
  String get equipmentEmptyDetail;

  /// No description provided for @equipmentNone.
  ///
  /// In en, this message translates to:
  /// **'No equipment on your account yet'**
  String get equipmentNone;

  /// No description provided for @amcUntil.
  ///
  /// In en, this message translates to:
  /// **'AMC until {date}'**
  String amcUntil(String date);

  /// No description provided for @amcCovered.
  ///
  /// In en, this message translates to:
  /// **'On AMC'**
  String get amcCovered;

  /// No description provided for @fieldInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get fieldInstalled;

  /// No description provided for @unitRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for help with this unit'**
  String get unitRequestsTitle;

  /// No description provided for @unitHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Past requests'**
  String get unitHistoryTitle;

  /// No description provided for @unitHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests for this unit yet.'**
  String get unitHistoryEmpty;

  /// No description provided for @unitOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open request} other{{count} open requests}}'**
  String unitOpenRequests(int count);

  /// No description provided for @requestTypeLater.
  ///
  /// In en, this message translates to:
  /// **'Coming to the app soon. Use the web portal or call your branch for now.'**
  String get requestTypeLater;

  /// No description provided for @requestHelp.
  ///
  /// In en, this message translates to:
  /// **'Request help'**
  String get requestHelp;

  /// No description provided for @raiseUnitTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get raiseUnitTitle;

  /// No description provided for @raisePickUnit.
  ///
  /// In en, this message translates to:
  /// **'Choose the unit'**
  String get raisePickUnit;

  /// No description provided for @raiseUnitRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the unit you need help with.'**
  String get raiseUnitRequired;

  /// No description provided for @raiseChangeUnit.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get raiseChangeUnit;

  /// No description provided for @raiseTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you need help with?'**
  String get raiseTypeTitle;

  /// No description provided for @raiseNoTypes.
  ///
  /// In en, this message translates to:
  /// **'Requests can\'t be raised for this unit in the app. Call your Car & General branch.'**
  String get raiseNoTypes;

  /// No description provided for @unitPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Which unit?'**
  String get unitPickerTitle;

  /// No description provided for @raiseTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} request'**
  String raiseTitle(String type);

  /// No description provided for @raiseDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get raiseDescriptionLabel;

  /// No description provided for @raiseDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem or the work you need'**
  String get raiseDescriptionHint;

  /// No description provided for @raiseDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe what you need'**
  String get raiseDescriptionRequired;

  /// No description provided for @raiseDescriptionShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least 10 characters'**
  String get raiseDescriptionShort;

  /// No description provided for @raisePreferredDate.
  ///
  /// In en, this message translates to:
  /// **'Preferred date (optional)'**
  String get raisePreferredDate;

  /// No description provided for @raisePickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get raisePickDate;

  /// No description provided for @raiseClearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get raiseClearDate;

  /// No description provided for @raiseContactName.
  ///
  /// In en, this message translates to:
  /// **'On-site contact (optional)'**
  String get raiseContactName;

  /// No description provided for @raiseContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact phone (optional)'**
  String get raiseContactPhone;

  /// No description provided for @raisePhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use 7 to 30 digits, spaces or + ( ) -'**
  String get raisePhoneInvalid;

  /// No description provided for @raiseMachineDown.
  ///
  /// In en, this message translates to:
  /// **'The machine is down'**
  String get raiseMachineDown;

  /// No description provided for @raiseMachineDownHint.
  ///
  /// In en, this message translates to:
  /// **'Marks the request urgent'**
  String get raiseMachineDownHint;

  /// No description provided for @raiseBillingTitle.
  ///
  /// In en, this message translates to:
  /// **'This unit is on an AMC. How should this be billed?'**
  String get raiseBillingTitle;

  /// No description provided for @raiseBillingAmc.
  ///
  /// In en, this message translates to:
  /// **'Use my AMC'**
  String get raiseBillingAmc;

  /// No description provided for @raiseBillingPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid service'**
  String get raiseBillingPaid;

  /// No description provided for @raiseBillingRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose AMC or paid service'**
  String get raiseBillingRequired;

  /// No description provided for @raiseSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get raiseSubmit;

  /// No description provided for @raiseSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get raiseSending;

  /// No description provided for @orderLineLabel.
  ///
  /// In en, this message translates to:
  /// **'Product line'**
  String get orderLineLabel;

  /// No description provided for @orderSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search parts by code or name'**
  String get orderSearchHint;

  /// No description provided for @orderSearchMin.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters to search'**
  String get orderSearchMin;

  /// No description provided for @orderNoHits.
  ///
  /// In en, this message translates to:
  /// **'No parts match that search'**
  String get orderNoHits;

  /// No description provided for @orderAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get orderAdd;

  /// No description provided for @orderAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get orderAdded;

  /// No description provided for @orderPickedTitle.
  ///
  /// In en, this message translates to:
  /// **'Parts to order'**
  String get orderPickedTitle;

  /// No description provided for @orderNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No parts added yet. Search above, or describe what you need below.'**
  String get orderNoneYet;

  /// No description provided for @orderMaxParts.
  ///
  /// In en, this message translates to:
  /// **'You can order up to {max} parts at a time'**
  String orderMaxParts(int max);

  /// No description provided for @orderNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get orderNoteLabel;

  /// No description provided for @orderNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else we should know, or the parts in words'**
  String get orderNoteHint;

  /// No description provided for @orderNeedsSomething.
  ///
  /// In en, this message translates to:
  /// **'Add parts, or describe what you need (at least 10 characters)'**
  String get orderNeedsSomething;

  /// No description provided for @orderNoLines.
  ///
  /// In en, this message translates to:
  /// **'No product lines are set up for ordering. Call your Car & General branch.'**
  String get orderNoLines;

  /// No description provided for @orderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Parts can\'t be ordered in the app for your account. Call your Car & General branch.'**
  String get orderUnavailable;

  /// No description provided for @requestsOpenTab.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get requestsOpenTab;

  /// No description provided for @requestsClosedTab.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get requestsClosedTab;

  /// No description provided for @requestsEmptyOpen.
  ///
  /// In en, this message translates to:
  /// **'No open requests'**
  String get requestsEmptyOpen;

  /// No description provided for @requestsEmptyClosed.
  ///
  /// In en, this message translates to:
  /// **'No closed requests'**
  String get requestsEmptyClosed;

  /// No description provided for @requestRaisedOn.
  ///
  /// In en, this message translates to:
  /// **'Raised {date}'**
  String requestRaisedOn(String date);

  /// No description provided for @requestVisitOn.
  ///
  /// In en, this message translates to:
  /// **'Visit {date}'**
  String requestVisitOn(String date);

  /// No description provided for @requestUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get requestUrgent;

  /// No description provided for @requestProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get requestProgressTitle;

  /// No description provided for @requestStepSkipped.
  ///
  /// In en, this message translates to:
  /// **'Not needed'**
  String get requestStepSkipped;

  /// No description provided for @requestDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get requestDetailsTitle;

  /// No description provided for @requestYourRequest.
  ///
  /// In en, this message translates to:
  /// **'Your request'**
  String get requestYourRequest;

  /// No description provided for @requestPreferredDate.
  ///
  /// In en, this message translates to:
  /// **'Preferred date'**
  String get requestPreferredDate;

  /// No description provided for @requestVisitTime.
  ///
  /// In en, this message translates to:
  /// **'Visit time'**
  String get requestVisitTime;

  /// No description provided for @requestBilling.
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get requestBilling;

  /// No description provided for @requestTechnician.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get requestTechnician;

  /// No description provided for @requestTeam.
  ///
  /// In en, this message translates to:
  /// **'With'**
  String get requestTeam;

  /// No description provided for @requestConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get requestConversationTitle;

  /// No description provided for @requestNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Write below and our team will reply here.'**
  String get requestNoMessages;

  /// No description provided for @requestReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get requestReplyHint;

  /// No description provided for @chatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatYesterday;

  /// No description provided for @requestSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get requestSend;

  /// No description provided for @requestSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get requestSending;

  /// No description provided for @requestAttachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach a photo'**
  String get requestAttachPhoto;

  /// No description provided for @requestReplyClosed.
  ///
  /// In en, this message translates to:
  /// **'This request is closed. Raise a new request if you need more help.'**
  String get requestReplyClosed;

  /// No description provided for @requestMessageShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least 2 characters, or attach a file'**
  String get requestMessageShort;

  /// No description provided for @requestTooManyFiles.
  ///
  /// In en, this message translates to:
  /// **'Attach {max} files at most'**
  String requestTooManyFiles(int max);

  /// No description provided for @requestFileTooBig.
  ///
  /// In en, this message translates to:
  /// **'Each file must be {mb} MB or smaller'**
  String requestFileTooBig(int mb);

  /// No description provided for @requestMessageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent.'**
  String get requestMessageSent;

  /// No description provided for @requestQuoteWaiting.
  ///
  /// In en, this message translates to:
  /// **'A quotation is waiting for you'**
  String get requestQuoteWaiting;

  /// No description provided for @requestProposalWaiting.
  ///
  /// In en, this message translates to:
  /// **'An AMC proposal is waiting for you'**
  String get requestProposalWaiting;

  /// No description provided for @requestFeedbackWaiting.
  ///
  /// In en, this message translates to:
  /// **'How did we do? Your feedback helps'**
  String get requestFeedbackWaiting;

  /// No description provided for @fileOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be opened on this phone.'**
  String get fileOpenFailed;

  /// No description provided for @fileDownloading.
  ///
  /// In en, this message translates to:
  /// **'Opening {name}…'**
  String fileDownloading(String name);

  /// No description provided for @customerAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get customerAccountTitle;

  /// No description provided for @fieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @fieldCustomerCode.
  ///
  /// In en, this message translates to:
  /// **'Customer code'**
  String get fieldCustomerCode;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @customerSignOutAllBody.
  ///
  /// In en, this message translates to:
  /// **'This signs you out on every phone and tablet, including this one.'**
  String get customerSignOutAllBody;

  /// No description provided for @attachAction.
  ///
  /// In en, this message translates to:
  /// **'Attach a photo or file'**
  String get attachAction;

  /// No description provided for @attachDocument.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get attachDocument;

  /// No description provided for @attachmentTypeRefused.
  ///
  /// In en, this message translates to:
  /// **'That file type can’t be attached. Use {types}.'**
  String attachmentTypeRefused(String types);

  /// No description provided for @navOrderUnits.
  ///
  /// In en, this message translates to:
  /// **'Order units'**
  String get navOrderUnits;

  /// No description provided for @unitsSameAsThis.
  ///
  /// In en, this message translates to:
  /// **'Another one like this unit'**
  String get unitsSameAsThis;

  /// No description provided for @unitsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search models by name or code'**
  String get unitsSearchHint;

  /// No description provided for @unitsMax.
  ///
  /// In en, this message translates to:
  /// **'You can ask for up to {max} units at a time'**
  String unitsMax(int max);

  /// No description provided for @unitsPickedTitle.
  ///
  /// In en, this message translates to:
  /// **'Units you want'**
  String get unitsPickedTitle;

  /// No description provided for @unitsNoneYet.
  ///
  /// In en, this message translates to:
  /// **'Search above for a model, or describe what you need below.'**
  String get unitsNoneYet;

  /// No description provided for @unitsReplacesDefault.
  ///
  /// In en, this message translates to:
  /// **'Adding a model from the search replaces \"another one like this unit\".'**
  String get unitsReplacesDefault;

  /// No description provided for @unitsNeedsSomething.
  ///
  /// In en, this message translates to:
  /// **'Add a unit, or describe what you need (at least 10 characters)'**
  String get unitsNeedsSomething;

  /// No description provided for @amcTitle.
  ///
  /// In en, this message translates to:
  /// **'Annual Maintenance Contract'**
  String get amcTitle;

  /// No description provided for @amcHasCurrent.
  ///
  /// In en, this message translates to:
  /// **'This unit already has an active AMC ({label}, until {date}).'**
  String amcHasCurrent(String label, String date);

  /// No description provided for @amcHasCurrentNoDate.
  ///
  /// In en, this message translates to:
  /// **'This unit already has an active AMC ({label}).'**
  String amcHasCurrentNoDate(String label);

  /// No description provided for @amcChangeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you want to change your current AMC? The new contract replaces it once it\'s signed.'**
  String get amcChangeQuestion;

  /// No description provided for @amcChangeYes.
  ///
  /// In en, this message translates to:
  /// **'Change my AMC'**
  String get amcChangeYes;

  /// No description provided for @amcChangeNo.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get amcChangeNo;

  /// No description provided for @amcChanging.
  ///
  /// In en, this message translates to:
  /// **'Choosing a new AMC to replace the current one.'**
  String get amcChanging;

  /// No description provided for @amcPackagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a package'**
  String get amcPackagesTitle;

  /// No description provided for @amcCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom AMC'**
  String get amcCustom;

  /// No description provided for @amcCustomDetail.
  ///
  /// In en, this message translates to:
  /// **'Tell us how you use the unit and what you need covered.'**
  String get amcCustomDetail;

  /// No description provided for @amcCustomHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. We run two shifts a day; please propose a contract'**
  String get amcCustomHint;

  /// No description provided for @amcChooseOne.
  ///
  /// In en, this message translates to:
  /// **'Choose a package or Custom AMC'**
  String get amcChooseOne;

  /// No description provided for @amcNoPackages.
  ///
  /// In en, this message translates to:
  /// **'No packages are listed for this unit. Ask for a custom AMC.'**
  String get amcNoPackages;

  /// No description provided for @amcSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send AMC request'**
  String get amcSubmit;

  /// No description provided for @amcSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get amcSalesperson;

  /// No description provided for @amcPackageLabel.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get amcPackageLabel;

  /// No description provided for @amcContractTitle.
  ///
  /// In en, this message translates to:
  /// **'Your contract'**
  String get amcContractTitle;

  /// No description provided for @amcContractPeriod.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String amcContractPeriod(String from, String to);

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteLabel;

  /// No description provided for @quoteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm the quotation'**
  String get quoteConfirmTitle;

  /// No description provided for @quoteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm to go ahead with the work. Add your LPO or a note if you have one.'**
  String get quoteConfirmBody;

  /// No description provided for @quoteConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get quoteConfirmAction;

  /// No description provided for @proposalAcceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept the AMC proposal'**
  String get proposalAcceptTitle;

  /// No description provided for @proposalAcceptBody.
  ///
  /// In en, this message translates to:
  /// **'Upload the signed proposal. If you need changes first, reply in the conversation instead.'**
  String get proposalAcceptBody;

  /// No description provided for @proposalAcceptAction.
  ///
  /// In en, this message translates to:
  /// **'Send signed proposal'**
  String get proposalAcceptAction;

  /// No description provided for @proposalNeedsFile.
  ///
  /// In en, this message translates to:
  /// **'Attach the signed proposal'**
  String get proposalNeedsFile;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate this service'**
  String get feedbackTitle;

  /// No description provided for @feedbackAction.
  ///
  /// In en, this message translates to:
  /// **'Give feedback'**
  String get feedbackAction;

  /// No description provided for @feedbackRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'How did we do?'**
  String get feedbackRatingLabel;

  /// No description provided for @rating1.
  ///
  /// In en, this message translates to:
  /// **'Very poor'**
  String get rating1;

  /// No description provided for @rating2.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get rating2;

  /// No description provided for @rating3.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get rating3;

  /// No description provided for @rating4.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get rating4;

  /// No description provided for @rating5.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get rating5;

  /// No description provided for @feedbackRatingRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a rating'**
  String get feedbackRatingRequired;

  /// No description provided for @feedbackPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get feedbackPhone;

  /// No description provided for @feedbackBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get feedbackBranch;

  /// No description provided for @feedbackClassification.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get feedbackClassification;

  /// No description provided for @feedbackChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose one'**
  String get feedbackChoose;

  /// No description provided for @feedbackCompliment.
  ///
  /// In en, this message translates to:
  /// **'I have a compliment'**
  String get feedbackCompliment;

  /// No description provided for @feedbackComplimentHint.
  ///
  /// In en, this message translates to:
  /// **'What went well?'**
  String get feedbackComplimentHint;

  /// No description provided for @feedbackComplaint.
  ///
  /// In en, this message translates to:
  /// **'I have a complaint'**
  String get feedbackComplaint;

  /// No description provided for @feedbackComplaintHint.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get feedbackComplaintHint;

  /// No description provided for @feedbackSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackSubmit;

  /// No description provided for @feedbackGiven.
  ///
  /// In en, this message translates to:
  /// **'Thank you, we have your feedback on this request.'**
  String get feedbackGiven;

  /// No description provided for @feedbackOptionsFailed.
  ///
  /// In en, this message translates to:
  /// **'The feedback form couldn\'t load.'**
  String get feedbackOptionsFailed;

  /// No description provided for @requestStoppedNotice.
  ///
  /// In en, this message translates to:
  /// **'This request was closed without the work going ahead. If you still need help, raise a new request or call your branch.'**
  String get requestStoppedNotice;

  /// No description provided for @requestPartsCancelled.
  ///
  /// In en, this message translates to:
  /// **'This request was cancelled. If you still need parts, raise a new request or call your branch.'**
  String get requestPartsCancelled;

  /// No description provided for @requestUnitsCancelled.
  ///
  /// In en, this message translates to:
  /// **'This request was cancelled. If you still need the units, raise a new request or call your branch.'**
  String get requestUnitsCancelled;

  /// No description provided for @requestPartsBackOrder.
  ///
  /// In en, this message translates to:
  /// **'These parts are on back order. We\'ll update you here as soon as they arrive.'**
  String get requestPartsBackOrder;

  /// No description provided for @requestUnitsBackOrder.
  ///
  /// In en, this message translates to:
  /// **'These units are on back order. We\'ll update you here as soon as they arrive.'**
  String get requestUnitsBackOrder;

  /// No description provided for @requestAmcStopped.
  ///
  /// In en, this message translates to:
  /// **'This request was closed ({reason}). If you\'d still like an Annual Maintenance Contract, raise a new request from the unit\'s page or call your branch.'**
  String requestAmcStopped(String reason);

  /// No description provided for @requestAmcAccepted.
  ///
  /// In en, this message translates to:
  /// **'Thank you, we have your signed proposal. Your salesperson is finalising the contract and will confirm here when it\'s active.'**
  String get requestAmcAccepted;

  /// No description provided for @requestContractHint.
  ///
  /// In en, this message translates to:
  /// **'When this machine needs parts, a service, a repair or breakdown help, raise the request as usual and choose \"Use my AMC\".'**
  String get requestContractHint;

  /// No description provided for @requestRaised.
  ///
  /// In en, this message translates to:
  /// **'Raised'**
  String get requestRaised;

  /// No description provided for @requestRaisedByOn.
  ///
  /// In en, this message translates to:
  /// **'{date} by {who}'**
  String requestRaisedByOn(String date, String who);

  /// No description provided for @requestArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived on site'**
  String get requestArrived;

  /// No description provided for @requestCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get requestCompleted;

  /// No description provided for @requestSupplied.
  ///
  /// In en, this message translates to:
  /// **'Supplied'**
  String get requestSupplied;

  /// No description provided for @requestNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned yet'**
  String get requestNotAssigned;

  /// No description provided for @requestYourComments.
  ///
  /// In en, this message translates to:
  /// **'Your comments at sign-off'**
  String get requestYourComments;

  /// No description provided for @requestUnitHistory.
  ///
  /// In en, this message translates to:
  /// **'See this unit\'s full history'**
  String get requestUnitHistory;

  /// No description provided for @unitMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get unitMaintenance;

  /// No description provided for @unitUnderAmc.
  ///
  /// In en, this message translates to:
  /// **'Under AMC: {label}'**
  String unitUnderAmc(String label);

  /// No description provided for @unitUnderAmcUntil.
  ///
  /// In en, this message translates to:
  /// **'Under AMC: {label}, until {date}'**
  String unitUnderAmcUntil(String label, String date);

  /// No description provided for @unitNoAmc.
  ///
  /// In en, this message translates to:
  /// **'No active AMC'**
  String get unitNoAmc;

  /// No description provided for @unitAmcRenewHint.
  ///
  /// In en, this message translates to:
  /// **'This unit is under an AMC until {date}. Ask about renewal or an upgrade.'**
  String unitAmcRenewHint(String date);

  /// No description provided for @feedbackUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Feedback can\'t be sent just now'**
  String get feedbackUnavailable;

  /// No description provided for @feedbackUnavailableDetail.
  ///
  /// In en, this message translates to:
  /// **'The feedback form isn\'t set up on our side yet. Please try again later, or tell your Car & General contact.'**
  String get feedbackUnavailableDetail;

  /// No description provided for @feedbackTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get feedbackTryAgain;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmPasswordLabel;

  /// No description provided for @pwRuleLength.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters'**
  String get pwRuleLength;

  /// No description provided for @pwRuleUpper.
  ///
  /// In en, this message translates to:
  /// **'An upper-case letter'**
  String get pwRuleUpper;

  /// No description provided for @pwRuleLower.
  ///
  /// In en, this message translates to:
  /// **'A lower-case letter'**
  String get pwRuleLower;

  /// No description provided for @pwRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'A number'**
  String get pwRuleNumber;

  /// No description provided for @pwRuleDifferent.
  ///
  /// In en, this message translates to:
  /// **'Different from your current password'**
  String get pwRuleDifferent;

  /// No description provided for @pwMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match'**
  String get pwMismatch;

  /// No description provided for @pwRulesNotMet.
  ///
  /// In en, this message translates to:
  /// **'The new password needs everything in the list'**
  String get pwRulesNotMet;

  /// No description provided for @pwChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Other devices have been signed out.'**
  String get pwChanged;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get devicesTitle;

  /// No description provided for @deviceThis.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get deviceThis;

  /// No description provided for @deviceLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used {date}'**
  String deviceLastUsed(String date);

  /// No description provided for @deviceNotUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used yet'**
  String get deviceNotUsed;

  /// No description provided for @deviceUntil.
  ///
  /// In en, this message translates to:
  /// **'Signed in until {date}'**
  String deviceUntil(String date);

  /// No description provided for @devicesSignOutHint.
  ///
  /// In en, this message translates to:
  /// **'To sign out the other devices, use \"Sign out on all devices\" and then sign in again here.'**
  String get devicesSignOutHint;

  /// No description provided for @devicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No devices listed.'**
  String get devicesEmpty;

  /// No description provided for @amcPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get amcPeriodLabel;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
