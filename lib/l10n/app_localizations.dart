import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @freelancer.
  ///
  /// In en, this message translates to:
  /// **'Freelancer'**
  String get freelancer;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode - Data may be outdated'**
  String get offlineMode;

  /// No description provided for @jobsTab.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get jobsTab;

  /// No description provided for @myTasksTab.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get myTasksTab;

  /// No description provided for @contractsTab.
  ///
  /// In en, this message translates to:
  /// **'Contracts'**
  String get contractsTab;

  /// No description provided for @myJobsTab.
  ///
  /// In en, this message translates to:
  /// **'My Jobs'**
  String get myJobsTab;

  /// No description provided for @candidatesTab.
  ///
  /// In en, this message translates to:
  /// **'Candidates'**
  String get candidatesTab;

  /// No description provided for @addJobTaskTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Job/Task'**
  String get addJobTaskTooltip;

  /// No description provided for @chooseAction.
  ///
  /// In en, this message translates to:
  /// **'Choose an Action'**
  String get chooseAction;

  /// No description provided for @postNewJob.
  ///
  /// In en, this message translates to:
  /// **'Post a New Job'**
  String get postNewJob;

  /// No description provided for @assignTask.
  ///
  /// In en, this message translates to:
  /// **'Assign a Task'**
  String get assignTask;

  /// No description provided for @jobsUnavailableOffline.
  ///
  /// In en, this message translates to:
  /// **'Job listings are unavailable offline'**
  String get jobsUnavailableOffline;

  /// No description provided for @noJobsFound.
  ///
  /// In en, this message translates to:
  /// **'No available jobs found'**
  String get noJobsFound;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'Contracts are unavailable offline'**
  String get offlineMessage;

  /// No description provided for @noContractsFound.
  ///
  /// In en, this message translates to:
  /// **'You have no active contracts'**
  String get noContractsFound;

  /// No description provided for @noPostedJobs.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t posted any jobs yet'**
  String get noPostedJobs;

  /// No description provided for @noCandidatesFound.
  ///
  /// In en, this message translates to:
  /// **'No candidates have applied yet'**
  String get noCandidatesFound;

  /// No description provided for @noTasksFound.
  ///
  /// In en, this message translates to:
  /// **'You have no assigned tasks'**
  String get noTasksFound;

  /// No description provided for @noTasksCached.
  ///
  /// In en, this message translates to:
  /// **'No cached tasks found'**
  String get noTasksCached;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @fullTime.
  ///
  /// In en, this message translates to:
  /// **'Full-time'**
  String get fullTime;

  /// No description provided for @partTime.
  ///
  /// In en, this message translates to:
  /// **'Part-time'**
  String get partTime;

  /// No description provided for @applyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply Now'**
  String get applyNow;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get perMonth;

  /// No description provided for @perHour.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get perHour;

  /// No description provided for @na.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get na;

  /// No description provided for @withText.
  ///
  /// In en, this message translates to:
  /// **'With: '**
  String get withText;

  /// No description provided for @jobText.
  ///
  /// In en, this message translates to:
  /// **'Job: '**
  String get jobText;

  /// No description provided for @contractWith.
  ///
  /// In en, this message translates to:
  /// **'Contract with '**
  String get contractWith;

  /// No description provided for @activeContract.
  ///
  /// In en, this message translates to:
  /// **'Contract active'**
  String get activeContract;

  /// No description provided for @applicants.
  ///
  /// In en, this message translates to:
  /// **'candidate(s) applied'**
  String get applicants;

  /// No description provided for @appliedForJob.
  ///
  /// In en, this message translates to:
  /// **'Applied for: '**
  String get appliedForJob;

  /// No description provided for @experience.
  ///
  /// In en, this message translates to:
  /// **'Experience: '**
  String get experience;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get years;

  /// No description provided for @refuse.
  ///
  /// In en, this message translates to:
  /// **'Refuse'**
  String get refuse;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @fromText.
  ///
  /// In en, this message translates to:
  /// **'From: '**
  String get fromText;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due: '**
  String get dueDate;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch Language'**
  String get switchLanguage;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @onboarding_title_1.
  ///
  /// In en, this message translates to:
  /// **'Find Your Opportunity'**
  String get onboarding_title_1;

  /// No description provided for @onboarding_body_1.
  ///
  /// In en, this message translates to:
  /// **'Discover thousands of job opportunities tailored for your skills and experience.'**
  String get onboarding_body_1;

  /// No description provided for @onboarding_title_2.
  ///
  /// In en, this message translates to:
  /// **'Hire Top Talent'**
  String get onboarding_title_2;

  /// No description provided for @onboarding_body_2.
  ///
  /// In en, this message translates to:
  /// **'Post your job and connect with professional freelancers from around the world.'**
  String get onboarding_body_2;

  /// No description provided for @onboarding_title_3.
  ///
  /// In en, this message translates to:
  /// **'Manage Your Work'**
  String get onboarding_title_3;

  /// No description provided for @onboarding_body_3.
  ///
  /// In en, this message translates to:
  /// **'Assign tasks, track progress, and collaborate seamlessly all in one place.'**
  String get onboarding_body_3;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
