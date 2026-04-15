import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'i18n/app_localizations.dart';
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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[];

  /// No description provided for @ambassador_activeAmbassadors.
  ///
  /// In en, this message translates to:
  /// **'Active Ambassadors'**
  String get ambassador_activeAmbassadors;

  /// No description provided for @ambassador_averageMonthlyEarning.
  ///
  /// In en, this message translates to:
  /// **'Average Monthly Earning'**
  String get ambassador_averageMonthlyEarning;

  /// No description provided for @ambassador_congratulationsMessage.
  ///
  /// In en, this message translates to:
  /// **'🎉 Congratulations! You are now approved as a Health Ambassador!'**
  String get ambassador_congratulationsMessage;

  /// No description provided for @ambassador_viewDashboardAction.
  ///
  /// In en, this message translates to:
  /// **'View Dashboard'**
  String get ambassador_viewDashboardAction;

  /// No description provided for @ambassador_title.
  ///
  /// In en, this message translates to:
  /// **'Health Ambassador'**
  String get ambassador_title;

  /// No description provided for @ambassador_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Service for Community Health'**
  String get ambassador_subtitle;

  /// No description provided for @ambassador_whatIs.
  ///
  /// In en, this message translates to:
  /// **'What is Health Ambassador?'**
  String get ambassador_whatIs;

  /// No description provided for @ambassador_description.
  ///
  /// In en, this message translates to:
  /// **'Health ambassadors are community leaders who help improve health services for migrant workers. You also get rewards for your services.'**
  String get ambassador_description;

  /// No description provided for @ambassador_earningOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Earning Opportunities'**
  String get ambassador_earningOpportunities;

  /// No description provided for @ambassador_earning1.
  ///
  /// In en, this message translates to:
  /// **'💰 Referral Code - ₹50 per person'**
  String get ambassador_earning1;

  /// No description provided for @ambassador_earning2.
  ///
  /// In en, this message translates to:
  /// **'🏥 Health Camp Assistance - ₹200-500'**
  String get ambassador_earning2;

  /// No description provided for @ambassador_earning3.
  ///
  /// In en, this message translates to:
  /// **'📋 Community Survey - ₹300-800'**
  String get ambassador_earning3;

  /// No description provided for @ambassador_earning4.
  ///
  /// In en, this message translates to:
  /// **'🚨 Emergency Reporting - ₹100-300'**
  String get ambassador_earning4;

  /// No description provided for @ambassador_applyButton.
  ///
  /// In en, this message translates to:
  /// **'Apply to become Ambassador'**
  String get ambassador_applyButton;

  /// No description provided for @ambassador_pendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval...'**
  String get ambassador_pendingApproval;

  /// No description provided for @ambassador_approvedAmbassador.
  ///
  /// In en, this message translates to:
  /// **'Approved Ambassador'**
  String get ambassador_approvedAmbassador;

  /// No description provided for @ambassador_viewDashboard.
  ///
  /// In en, this message translates to:
  /// **'View Dashboard'**
  String get ambassador_viewDashboard;

  /// No description provided for @ambassador_eligibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Eligibility Criteria'**
  String get ambassador_eligibilityTitle;

  /// No description provided for @ambassador_applyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply Now'**
  String get ambassador_applyNow;

  /// No description provided for @ambassador_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get ambassador_cancel;

  /// No description provided for @ambassador_successMessage.
  ///
  /// In en, this message translates to:
  /// **'Your application has been successfully submitted! Check approval in 24-48 hours.'**
  String get ambassador_successMessage;

  /// No description provided for @ambassador_criteriaItem1.
  ///
  /// In en, this message translates to:
  /// **'• Migrant worker (3+ years experience)'**
  String get ambassador_criteriaItem1;

  /// No description provided for @ambassador_criteriaItem2.
  ///
  /// In en, this message translates to:
  /// **'• Resident in Kerala for 2+ years'**
  String get ambassador_criteriaItem2;

  /// No description provided for @ambassador_criteriaItem3.
  ///
  /// In en, this message translates to:
  /// **'• Basic health knowledge'**
  String get ambassador_criteriaItem3;

  /// No description provided for @ambassador_criteriaItem4.
  ///
  /// In en, this message translates to:
  /// **'• Community respected image'**
  String get ambassador_criteriaItem4;

  /// No description provided for @ambassador_criteriaItem5.
  ///
  /// In en, this message translates to:
  /// **'• Local language communication'**
  String get ambassador_criteriaItem5;

  /// No description provided for @ambassador_criteriaItem6.
  ///
  /// In en, this message translates to:
  /// **'• Age: 18-55 years'**
  String get ambassador_criteriaItem6;

  /// No description provided for @ambassadorDashboard_title.
  ///
  /// In en, this message translates to:
  /// **'Ambassador Dashboard'**
  String get ambassadorDashboard_title;

  /// No description provided for @ambassadorDashboard_dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get ambassadorDashboard_dashboard;

  /// No description provided for @ambassadorDashboard_overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get ambassadorDashboard_overview;

  /// No description provided for @ambassadorDashboard_tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get ambassadorDashboard_tasks;

  /// No description provided for @ambassadorDashboard_earnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get ambassadorDashboard_earnings;

  /// No description provided for @ambassadorDashboard_referrals.
  ///
  /// In en, this message translates to:
  /// **'Referrals'**
  String get ambassadorDashboard_referrals;

  /// No description provided for @ambassadorDashboard_totalEarnings.
  ///
  /// In en, this message translates to:
  /// **'Total Earnings'**
  String get ambassadorDashboard_totalEarnings;

  /// No description provided for @ambassadorDashboard_completedTasks.
  ///
  /// In en, this message translates to:
  /// **'Completed Tasks'**
  String get ambassadorDashboard_completedTasks;

  /// No description provided for @ambassadorDashboard_pendingTasks.
  ///
  /// In en, this message translates to:
  /// **'Pending Tasks'**
  String get ambassadorDashboard_pendingTasks;

  /// No description provided for @ambassadorDashboard_yourReferralCode.
  ///
  /// In en, this message translates to:
  /// **'Your Referral Code'**
  String get ambassadorDashboard_yourReferralCode;

  /// No description provided for @ambassadorDashboard_copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get ambassadorDashboard_copyCode;

  /// No description provided for @ambassadorDashboard_acceptTask.
  ///
  /// In en, this message translates to:
  /// **'Accept Task'**
  String get ambassadorDashboard_acceptTask;

  /// No description provided for @ambassadorDashboard_submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit Report'**
  String get ambassadorDashboard_submitReport;

  /// No description provided for @ambassadorDashboard_rewardAmount.
  ///
  /// In en, this message translates to:
  /// **'Reward Amount'**
  String get ambassadorDashboard_rewardAmount;

  /// No description provided for @ambassadorDashboard_availableTasks.
  ///
  /// In en, this message translates to:
  /// **'Available Tasks'**
  String get ambassadorDashboard_availableTasks;

  /// No description provided for @ambassadorDashboard_referralsStatCard.
  ///
  /// In en, this message translates to:
  /// **'Referrals'**
  String get ambassadorDashboard_referralsStatCard;

  /// No description provided for @ambassadorDashboard_shareCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'Share this code with migrants. You earn ₹50 for every 5 people who register!'**
  String get ambassadorDashboard_shareCodeMessage;

  /// No description provided for @ambassadorDashboard_recentActivities.
  ///
  /// In en, this message translates to:
  /// **'Recent Activities'**
  String get ambassadorDashboard_recentActivities;

  /// No description provided for @ambassadorDashboard_earningsHistory.
  ///
  /// In en, this message translates to:
  /// **'Earnings History'**
  String get ambassadorDashboard_earningsHistory;

  /// No description provided for @ambassadorDashboard_referralProgram.
  ///
  /// In en, this message translates to:
  /// **'Referral Program'**
  String get ambassadorDashboard_referralProgram;

  /// No description provided for @ambassadorDashboard_yourCode.
  ///
  /// In en, this message translates to:
  /// **'Your Code:'**
  String get ambassadorDashboard_yourCode;

  /// No description provided for @ambassadorDashboard_totalReferralsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Referrals:'**
  String get ambassadorDashboard_totalReferralsLabel;

  /// No description provided for @ambassadorDashboard_earnedFromReferrals.
  ///
  /// In en, this message translates to:
  /// **'Earned from Referrals:'**
  String get ambassadorDashboard_earnedFromReferrals;

  /// No description provided for @ambassadorDashboard_referralTip.
  ///
  /// In en, this message translates to:
  /// **'💡 Share your code when migrants install KERIS app. Earn ₹50 for every 5 successful registrations!'**
  String get ambassadorDashboard_referralTip;

  /// No description provided for @ambassadorDashboard_available.
  ///
  /// In en, this message translates to:
  /// **'AVAILABLE'**
  String get ambassadorDashboard_available;

  /// No description provided for @ambassadorDashboard_assigned.
  ///
  /// In en, this message translates to:
  /// **'ASSIGNED'**
  String get ambassadorDashboard_assigned;

  /// No description provided for @ambassadorDashboard_surveyCompleted.
  ///
  /// In en, this message translates to:
  /// **'📋 Survey completed'**
  String get ambassadorDashboard_surveyCompleted;

  /// No description provided for @ambassadorDashboard_surveyEarned.
  ///
  /// In en, this message translates to:
  /// **'₹500 earned'**
  String get ambassadorDashboard_surveyEarned;

  /// No description provided for @ambassadorDashboard_newReferrals.
  ///
  /// In en, this message translates to:
  /// **'👥 5 new referrals'**
  String get ambassadorDashboard_newReferrals;

  /// No description provided for @ambassadorDashboard_referralEarned.
  ///
  /// In en, this message translates to:
  /// **'₹250 earned'**
  String get ambassadorDashboard_referralEarned;

  /// No description provided for @ambassadorDashboard_campAssistance.
  ///
  /// In en, this message translates to:
  /// **'🏥 Camp assistance'**
  String get ambassadorDashboard_campAssistance;

  /// No description provided for @ambassadorDashboard_campEarned.
  ///
  /// In en, this message translates to:
  /// **'₹300 earned'**
  String get ambassadorDashboard_campEarned;

  /// No description provided for @ambassadorDashboard_task1Title.
  ///
  /// In en, this message translates to:
  /// **'Community Health Survey - Perumbavoor'**
  String get ambassadorDashboard_task1Title;

  /// No description provided for @ambassadorDashboard_task1Description.
  ///
  /// In en, this message translates to:
  /// **'Conduct health survey of 50 migrant families'**
  String get ambassadorDashboard_task1Description;

  /// No description provided for @ambassadorDashboard_task1Deadline.
  ///
  /// In en, this message translates to:
  /// **'September 25, 2025'**
  String get ambassadorDashboard_task1Deadline;

  /// No description provided for @ambassadorDashboard_task2Title.
  ///
  /// In en, this message translates to:
  /// **'Camp Assistance - Kochi Medical'**
  String get ambassadorDashboard_task2Title;

  /// No description provided for @ambassadorDashboard_task2Description.
  ///
  /// In en, this message translates to:
  /// **'Help organize health camp and guide patients'**
  String get ambassadorDashboard_task2Description;

  /// No description provided for @ambassadorDashboard_task2Deadline.
  ///
  /// In en, this message translates to:
  /// **'September 22, 2025'**
  String get ambassadorDashboard_task2Deadline;

  /// No description provided for @ambassadorDashboard_task3Title.
  ///
  /// In en, this message translates to:
  /// **'Emergency Case Report - Ernakulam'**
  String get ambassadorDashboard_task3Title;

  /// No description provided for @ambassadorDashboard_task3Description.
  ///
  /// In en, this message translates to:
  /// **'Report and follow up on emergency health case'**
  String get ambassadorDashboard_task3Description;

  /// No description provided for @ambassadorDashboard_task3Deadline.
  ///
  /// In en, this message translates to:
  /// **'September 20, 2025'**
  String get ambassadorDashboard_task3Deadline;

  /// No description provided for @ambassadorDashboard_referralCodeUsage.
  ///
  /// In en, this message translates to:
  /// **'Referral Code Usage'**
  String get ambassadorDashboard_referralCodeUsage;

  /// No description provided for @ambassadorDashboard_healthCampSupport.
  ///
  /// In en, this message translates to:
  /// **'Health Camp Support'**
  String get ambassadorDashboard_healthCampSupport;

  /// No description provided for @ambassadorDashboard_communitySurvey.
  ///
  /// In en, this message translates to:
  /// **'Community Survey'**
  String get ambassadorDashboard_communitySurvey;

  /// No description provided for @ambassadorDashboard_emergencyReporting.
  ///
  /// In en, this message translates to:
  /// **'Emergency Reporting'**
  String get ambassadorDashboard_emergencyReporting;

  /// No description provided for @ambassadorDashboard_paid.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get ambassadorDashboard_paid;

  /// No description provided for @ambassadorDashboard_pending.
  ///
  /// In en, this message translates to:
  /// **'pending'**
  String get ambassadorDashboard_pending;

  /// No description provided for @ambassadorDashboard_sep15.
  ///
  /// In en, this message translates to:
  /// **'Sep 15, 2025'**
  String get ambassadorDashboard_sep15;

  /// No description provided for @ambassadorDashboard_sep12.
  ///
  /// In en, this message translates to:
  /// **'Sep 12, 2025'**
  String get ambassadorDashboard_sep12;

  /// No description provided for @ambassadorDashboard_sep10.
  ///
  /// In en, this message translates to:
  /// **'Sep 10, 2025'**
  String get ambassadorDashboard_sep10;

  /// No description provided for @ambassadorDashboard_sep08.
  ///
  /// In en, this message translates to:
  /// **'Sep 08, 2025'**
  String get ambassadorDashboard_sep08;

  /// No description provided for @ambassadorDashboard_sep05.
  ///
  /// In en, this message translates to:
  /// **'Sep 05, 2025'**
  String get ambassadorDashboard_sep05;

  /// No description provided for @ambassadorDashboard_deadlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Deadline:'**
  String get ambassadorDashboard_deadlineLabel;

  /// No description provided for @ambassadorDashboard_taskAcceptedMessage.
  ///
  /// In en, this message translates to:
  /// **'Task accepted:'**
  String get ambassadorDashboard_taskAcceptedMessage;

  /// No description provided for @ambassadorDashboard_copyCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy Code -'**
  String get ambassadorDashboard_copyCodeMessage;

  /// No description provided for @camps_nearbyCamps.
  ///
  /// In en, this message translates to:
  /// **'Nearby Health Camps'**
  String get camps_nearbyCamps;

  /// No description provided for @camps_bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book Now'**
  String get camps_bookNow;

  /// No description provided for @camps_getDirections.
  ///
  /// In en, this message translates to:
  /// **'Get Directions'**
  String get camps_getDirections;

  /// No description provided for @camps_benefits.
  ///
  /// In en, this message translates to:
  /// **'Benefits'**
  String get camps_benefits;

  /// No description provided for @camps_seatsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Seats Available'**
  String get camps_seatsAvailable;

  /// No description provided for @camps_filterSeats.
  ///
  /// In en, this message translates to:
  /// **'Filter by Seats'**
  String get camps_filterSeats;

  /// No description provided for @camps_filterDistance.
  ///
  /// In en, this message translates to:
  /// **'Filter by Distance'**
  String get camps_filterDistance;

  /// No description provided for @camps_selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get camps_selectDate;

  /// No description provided for @camps_bookingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Booking Confirmation'**
  String get camps_bookingConfirmation;

  /// No description provided for @camps_campDetails.
  ///
  /// In en, this message translates to:
  /// **'Camp Details'**
  String get camps_campDetails;

  /// No description provided for @camps_confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get camps_confirmBooking;

  /// No description provided for @camps_bookingSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Booking Successful'**
  String get camps_bookingSuccessful;

  /// No description provided for @camps_alreadyBooked.
  ///
  /// In en, this message translates to:
  /// **'Already Booked'**
  String get camps_alreadyBooked;

  /// No description provided for @camps_kmAway.
  ///
  /// In en, this message translates to:
  /// **'km away'**
  String get camps_kmAway;

  /// No description provided for @camps_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get camps_cancel;

  /// No description provided for @camps_campName.
  ///
  /// In en, this message translates to:
  /// **'Camp Name'**
  String get camps_campName;

  /// No description provided for @camps_location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get camps_location;

  /// No description provided for @camps_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get camps_date;

  /// No description provided for @camps_time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get camps_time;

  /// No description provided for @camps_organizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get camps_organizer;

  /// No description provided for @camps_available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get camps_available;

  /// No description provided for @camps_otherCampBooked.
  ///
  /// In en, this message translates to:
  /// **'Other camp booked this day'**
  String get camps_otherCampBooked;

  /// No description provided for @camps_couldNotLaunchMaps.
  ///
  /// In en, this message translates to:
  /// **'Could not launch Google Maps'**
  String get camps_couldNotLaunchMaps;

  /// No description provided for @camps_couldNotOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Could not open Google Maps:'**
  String get camps_couldNotOpenMaps;

  /// No description provided for @camps_all.
  ///
  /// In en, this message translates to:
  /// **'ALL'**
  String get camps_all;

  /// No description provided for @camps_twentyPlus.
  ///
  /// In en, this message translates to:
  /// **'20+'**
  String get camps_twentyPlus;

  /// No description provided for @camps_thirtyPlus.
  ///
  /// In en, this message translates to:
  /// **'30+'**
  String get camps_thirtyPlus;

  /// No description provided for @camps_fortyPlus.
  ///
  /// In en, this message translates to:
  /// **'40+'**
  String get camps_fortyPlus;

  /// No description provided for @camps_fiftyPlus.
  ///
  /// In en, this message translates to:
  /// **'50+'**
  String get camps_fiftyPlus;

  /// No description provided for @camps_nearby.
  ///
  /// In en, this message translates to:
  /// **'NEARBY'**
  String get camps_nearby;

  /// No description provided for @camps_moderate.
  ///
  /// In en, this message translates to:
  /// **'MODERATE'**
  String get camps_moderate;

  /// No description provided for @camps_far.
  ///
  /// In en, this message translates to:
  /// **'FAR'**
  String get camps_far;

  /// No description provided for @camps_bandhuMobileClinic.
  ///
  /// In en, this message translates to:
  /// **'Bandhu Mobile Clinic'**
  String get camps_bandhuMobileClinic;

  /// No description provided for @camps_keralaCommunityHealthDrive.
  ///
  /// In en, this message translates to:
  /// **'Kerala Community Health Drive'**
  String get camps_keralaCommunityHealthDrive;

  /// No description provided for @camps_ruralHealthWellnessCamp.
  ///
  /// In en, this message translates to:
  /// **'Rural Health & Wellness Camp'**
  String get camps_ruralHealthWellnessCamp;

  /// No description provided for @camps_mobileHealthInitiative.
  ///
  /// In en, this message translates to:
  /// **'Mobile Health Initiative'**
  String get camps_mobileHealthInitiative;

  /// No description provided for @camps_digitalHealthAwarenessCamp.
  ///
  /// In en, this message translates to:
  /// **'Digital Health Awareness Camp'**
  String get camps_digitalHealthAwarenessCamp;

  /// No description provided for @camps_perumbavoorBengaliMarket.
  ///
  /// In en, this message translates to:
  /// **'Perumbavoor Bengali Market'**
  String get camps_perumbavoorBengaliMarket;

  /// No description provided for @camps_kochiMedicalCollege.
  ///
  /// In en, this message translates to:
  /// **'Kochi Medical College'**
  String get camps_kochiMedicalCollege;

  /// No description provided for @camps_thiruvananthapuramDistrictHospital.
  ///
  /// In en, this message translates to:
  /// **'Thiruvananthapuram District Hospital'**
  String get camps_thiruvananthapuramDistrictHospital;

  /// No description provided for @camps_palakkadCommunityCenter.
  ///
  /// In en, this message translates to:
  /// **'Palakkad Community Center'**
  String get camps_palakkadCommunityCenter;

  /// No description provided for @camps_kozhikodeMedicalHub.
  ///
  /// In en, this message translates to:
  /// **'Kozhikode Medical Hub'**
  String get camps_kozhikodeMedicalHub;

  /// No description provided for @camps_marketRoadPerumbavoor.
  ///
  /// In en, this message translates to:
  /// **'Market Road, Perumbavoor, Ernakulam District'**
  String get camps_marketRoadPerumbavoor;

  /// No description provided for @camps_kalamasseryKochi.
  ///
  /// In en, this message translates to:
  /// **'Kalamassery, Kochi, Ernakulam District'**
  String get camps_kalamasseryKochi;

  /// No description provided for @camps_medicalCollegeCampusTvm.
  ///
  /// In en, this message translates to:
  /// **'Medical College Campus, Thiruvananthapuram'**
  String get camps_medicalCollegeCampusTvm;

  /// No description provided for @camps_townHallRoadPalakkad.
  ///
  /// In en, this message translates to:
  /// **'Town Hall Road, Palakkad'**
  String get camps_townHallRoadPalakkad;

  /// No description provided for @camps_beachRoadKozhikode.
  ///
  /// In en, this message translates to:
  /// **'Beach Road, Kozhikode'**
  String get camps_beachRoadKozhikode;

  /// No description provided for @camps_nineAmToThreePm.
  ///
  /// In en, this message translates to:
  /// **'9:00 AM - 3:00 PM'**
  String get camps_nineAmToThreePm;

  /// No description provided for @camps_eightAmToFivePm.
  ///
  /// In en, this message translates to:
  /// **'8:00 AM - 5:00 PM'**
  String get camps_eightAmToFivePm;

  /// No description provided for @camps_tenAmToFourPm.
  ///
  /// In en, this message translates to:
  /// **'10:00 AM - 4:00 PM'**
  String get camps_tenAmToFourPm;

  /// No description provided for @camps_sevenAmToTwoPm.
  ///
  /// In en, this message translates to:
  /// **'7:00 AM - 2:00 PM'**
  String get camps_sevenAmToTwoPm;

  /// No description provided for @camps_nineAmToSixPm.
  ///
  /// In en, this message translates to:
  /// **'9:00 AM - 6:00 PM'**
  String get camps_nineAmToSixPm;

  /// No description provided for @camps_september18.
  ///
  /// In en, this message translates to:
  /// **'September 18, 2025'**
  String get camps_september18;

  /// No description provided for @camps_september19.
  ///
  /// In en, this message translates to:
  /// **'September 19, 2025'**
  String get camps_september19;

  /// No description provided for @camps_september20.
  ///
  /// In en, this message translates to:
  /// **'September 20, 2025'**
  String get camps_september20;

  /// No description provided for @camps_september21.
  ///
  /// In en, this message translates to:
  /// **'September 21, 2025'**
  String get camps_september21;

  /// No description provided for @camps_september22.
  ///
  /// In en, this message translates to:
  /// **'September 22, 2025'**
  String get camps_september22;

  /// No description provided for @camps_september23.
  ///
  /// In en, this message translates to:
  /// **'September 23, 2025'**
  String get camps_september23;

  /// No description provided for @camps_september24.
  ///
  /// In en, this message translates to:
  /// **'September 24, 2025'**
  String get camps_september24;

  /// No description provided for @camps_september25.
  ///
  /// In en, this message translates to:
  /// **'September 25, 2025'**
  String get camps_september25;

  /// No description provided for @camps_september26.
  ///
  /// In en, this message translates to:
  /// **'September 26, 2025'**
  String get camps_september26;

  /// No description provided for @camps_keralaHealthDepartment.
  ///
  /// In en, this message translates to:
  /// **'Kerala Health Department'**
  String get camps_keralaHealthDepartment;

  /// No description provided for @camps_kochiMedicalCollegeOrg.
  ///
  /// In en, this message translates to:
  /// **'Kochi Medical College'**
  String get camps_kochiMedicalCollegeOrg;

  /// No description provided for @camps_districtHealthAuthority.
  ///
  /// In en, this message translates to:
  /// **'District Health Authority'**
  String get camps_districtHealthAuthority;

  /// No description provided for @camps_palakkadHealthSociety.
  ///
  /// In en, this message translates to:
  /// **'Palakkad Health Society'**
  String get camps_palakkadHealthSociety;

  /// No description provided for @camps_kozhikodeTechHealth.
  ///
  /// In en, this message translates to:
  /// **'Kozhikode Tech Health'**
  String get camps_kozhikodeTechHealth;

  /// No description provided for @camps_freeCompleteHealthCheckup.
  ///
  /// In en, this message translates to:
  /// **'Free Complete Health Checkup'**
  String get camps_freeCompleteHealthCheckup;

  /// No description provided for @camps_bloodPressureSugarMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure & Sugar Monitoring'**
  String get camps_bloodPressureSugarMonitoring;

  /// No description provided for @camps_diabetesScreeningConsultation.
  ///
  /// In en, this message translates to:
  /// **'Diabetes Screening & Consultation'**
  String get camps_diabetesScreeningConsultation;

  /// No description provided for @camps_freeMedicineDistribution.
  ///
  /// In en, this message translates to:
  /// **'Free Medicine Distribution'**
  String get camps_freeMedicineDistribution;

  /// No description provided for @camps_eyeDentalExamination.
  ///
  /// In en, this message translates to:
  /// **'Eye & Dental Examination'**
  String get camps_eyeDentalExamination;

  /// No description provided for @camps_bmiWeightAssessment.
  ///
  /// In en, this message translates to:
  /// **'BMI & Weight Assessment'**
  String get camps_bmiWeightAssessment;

  /// No description provided for @camps_comprehensiveHealthScreening.
  ///
  /// In en, this message translates to:
  /// **'Comprehensive Health Screening'**
  String get camps_comprehensiveHealthScreening;

  /// No description provided for @camps_cardiologyConsultation.
  ///
  /// In en, this message translates to:
  /// **'Cardiology Consultation'**
  String get camps_cardiologyConsultation;

  /// No description provided for @camps_cancerDetectionScreening.
  ///
  /// In en, this message translates to:
  /// **'Cancer Detection & Screening'**
  String get camps_cancerDetectionScreening;

  /// No description provided for @camps_mentalHealthCounseling.
  ///
  /// In en, this message translates to:
  /// **'Mental Health Counseling'**
  String get camps_mentalHealthCounseling;

  /// No description provided for @camps_childImmunizationProgram.
  ///
  /// In en, this message translates to:
  /// **'Child Immunization Program'**
  String get camps_childImmunizationProgram;

  /// No description provided for @camps_womenHealthCheckup.
  ///
  /// In en, this message translates to:
  /// **'Women Health Checkup'**
  String get camps_womenHealthCheckup;

  /// No description provided for @camps_heartLungScreening.
  ///
  /// In en, this message translates to:
  /// **'Heart & Lung Screening'**
  String get camps_heartLungScreening;

  /// No description provided for @camps_orthopaedicConsultation.
  ///
  /// In en, this message translates to:
  /// **'Orthopaedic Consultation'**
  String get camps_orthopaedicConsultation;

  /// No description provided for @camps_nutritionDietGuidance.
  ///
  /// In en, this message translates to:
  /// **'Nutrition & Diet Guidance'**
  String get camps_nutritionDietGuidance;

  /// No description provided for @camps_physiotherapySession.
  ///
  /// In en, this message translates to:
  /// **'Physiotherapy Session'**
  String get camps_physiotherapySession;

  /// No description provided for @camps_seniorCitizenSpecialCare.
  ///
  /// In en, this message translates to:
  /// **'Senior Citizen Special Care'**
  String get camps_seniorCitizenSpecialCare;

  /// No description provided for @camps_healthEducationWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Health Education Workshop'**
  String get camps_healthEducationWorkshop;

  /// No description provided for @camps_prenatalCareCounseling.
  ///
  /// In en, this message translates to:
  /// **'Prenatal Care & Counseling'**
  String get camps_prenatalCareCounseling;

  /// No description provided for @camps_childDevelopmentAssessment.
  ///
  /// In en, this message translates to:
  /// **'Child Development Assessment'**
  String get camps_childDevelopmentAssessment;

  /// No description provided for @camps_vaccinationImmunization.
  ///
  /// In en, this message translates to:
  /// **'Vaccination & Immunization'**
  String get camps_vaccinationImmunization;

  /// No description provided for @camps_elderCareServices.
  ///
  /// In en, this message translates to:
  /// **'Elder Care Services'**
  String get camps_elderCareServices;

  /// No description provided for @camps_healthInsuranceEnrollment.
  ///
  /// In en, this message translates to:
  /// **'Health Insurance Enrollment'**
  String get camps_healthInsuranceEnrollment;

  /// No description provided for @camps_telemedicineConsultation.
  ///
  /// In en, this message translates to:
  /// **'Telemedicine Consultation'**
  String get camps_telemedicineConsultation;

  /// No description provided for @camps_digitalHealthRecordSetup.
  ///
  /// In en, this message translates to:
  /// **'Digital Health Record Setup'**
  String get camps_digitalHealthRecordSetup;

  /// No description provided for @camps_telemedicineTraining.
  ///
  /// In en, this message translates to:
  /// **'Telemedicine Training'**
  String get camps_telemedicineTraining;

  /// No description provided for @camps_healthAppDemonstration.
  ///
  /// In en, this message translates to:
  /// **'Health App Demonstration'**
  String get camps_healthAppDemonstration;

  /// No description provided for @camps_onlineDoctorConsultation.
  ///
  /// In en, this message translates to:
  /// **'Online Doctor Consultation'**
  String get camps_onlineDoctorConsultation;

  /// No description provided for @camps_healthMonitoringDevices.
  ///
  /// In en, this message translates to:
  /// **'Health Monitoring Devices'**
  String get camps_healthMonitoringDevices;

  /// No description provided for @camps_aiPoweredHealthAssessment.
  ///
  /// In en, this message translates to:
  /// **'AI-Powered Health Assessment'**
  String get camps_aiPoweredHealthAssessment;

  /// No description provided for @healthDetails_healthProfile.
  ///
  /// In en, this message translates to:
  /// **'Health Profile'**
  String get healthDetails_healthProfile;

  /// No description provided for @healthDetails_personalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Info'**
  String get healthDetails_personalInfo;

  /// No description provided for @healthDetails_medicalHistory.
  ///
  /// In en, this message translates to:
  /// **'Medical History'**
  String get healthDetails_medicalHistory;

  /// No description provided for @healthDetails_currentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current Status'**
  String get healthDetails_currentStatus;

  /// No description provided for @healthDetails_medicalReports.
  ///
  /// In en, this message translates to:
  /// **'Medical Reports'**
  String get healthDetails_medicalReports;

  /// No description provided for @healthDetails_healthInsurance.
  ///
  /// In en, this message translates to:
  /// **'Health Insurance'**
  String get healthDetails_healthInsurance;

  /// No description provided for @healthDetails_bloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood Group'**
  String get healthDetails_bloodGroup;

  /// No description provided for @healthDetails_emergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact'**
  String get healthDetails_emergencyContact;

  /// No description provided for @healthDetails_chronicConditions.
  ///
  /// In en, this message translates to:
  /// **'Chronic Conditions'**
  String get healthDetails_chronicConditions;

  /// No description provided for @healthDetails_allergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get healthDetails_allergies;

  /// No description provided for @healthDetails_medications.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get healthDetails_medications;

  /// No description provided for @healthDetails_vaccinations.
  ///
  /// In en, this message translates to:
  /// **'Vaccinations'**
  String get healthDetails_vaccinations;

  /// No description provided for @healthDetails_alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get healthDetails_alerts;

  /// No description provided for @healthDetails_conditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get healthDetails_conditions;

  /// No description provided for @healthDetails_years.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get healthDetails_years;

  /// No description provided for @healthDetails_personalIdentification.
  ///
  /// In en, this message translates to:
  /// **'Personal Identification'**
  String get healthDetails_personalIdentification;

  /// No description provided for @healthDetails_emergencyInformation.
  ///
  /// In en, this message translates to:
  /// **'Emergency Information'**
  String get healthDetails_emergencyInformation;

  /// No description provided for @healthDetails_familyHistory.
  ///
  /// In en, this message translates to:
  /// **'Family History'**
  String get healthDetails_familyHistory;

  /// No description provided for @healthDetails_pastSurgeries.
  ///
  /// In en, this message translates to:
  /// **'Past Surgeries'**
  String get healthDetails_pastSurgeries;

  /// No description provided for @healthDetails_vitalSigns.
  ///
  /// In en, this message translates to:
  /// **'Vital Signs'**
  String get healthDetails_vitalSigns;

  /// No description provided for @healthDetails_lifestyleFactors.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle Factors'**
  String get healthDetails_lifestyleFactors;

  /// No description provided for @healthDetails_uploadMedicalReports.
  ///
  /// In en, this message translates to:
  /// **'Upload Medical Reports'**
  String get healthDetails_uploadMedicalReports;

  /// No description provided for @healthDetails_addLabReports.
  ///
  /// In en, this message translates to:
  /// **'Add lab reports, X-rays, prescriptions'**
  String get healthDetails_addLabReports;

  /// No description provided for @healthDetails_uploadFiles.
  ///
  /// In en, this message translates to:
  /// **'Upload Files'**
  String get healthDetails_uploadFiles;

  /// No description provided for @healthDetails_fileUploadComingSoon.
  ///
  /// In en, this message translates to:
  /// **'📁 File upload feature coming soon!'**
  String get healthDetails_fileUploadComingSoon;

  /// No description provided for @healthDetails_lastRecorded.
  ///
  /// In en, this message translates to:
  /// **'Last recorded:'**
  String get healthDetails_lastRecorded;

  /// No description provided for @healthDetails_fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get healthDetails_fullName;

  /// No description provided for @healthDetails_age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get healthDetails_age;

  /// No description provided for @healthDetails_gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get healthDetails_gender;

  /// No description provided for @healthDetails_occupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get healthDetails_occupation;

  /// No description provided for @healthDetails_contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get healthDetails_contact;

  /// No description provided for @healthDetails_healthId.
  ///
  /// In en, this message translates to:
  /// **'Health ID'**
  String get healthDetails_healthId;

  /// No description provided for @healthDetails_employer.
  ///
  /// In en, this message translates to:
  /// **'Employer'**
  String get healthDetails_employer;

  /// No description provided for @healthDetails_bloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure'**
  String get healthDetails_bloodPressure;

  /// No description provided for @healthDetails_pulse.
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get healthDetails_pulse;

  /// No description provided for @healthDetails_temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get healthDetails_temperature;

  /// No description provided for @healthDetails_oxygen.
  ///
  /// In en, this message translates to:
  /// **'Oxygen'**
  String get healthDetails_oxygen;

  /// No description provided for @healthDetails_bmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get healthDetails_bmi;

  /// No description provided for @healthDetails_smoking.
  ///
  /// In en, this message translates to:
  /// **'Smoking'**
  String get healthDetails_smoking;

  /// No description provided for @healthDetails_alcohol.
  ///
  /// In en, this message translates to:
  /// **'Alcohol'**
  String get healthDetails_alcohol;

  /// No description provided for @healthDetails_workEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Work Environment'**
  String get healthDetails_workEnvironment;

  /// No description provided for @healthDetails_id.
  ///
  /// In en, this message translates to:
  /// **'ID:'**
  String get healthDetails_id;

  /// No description provided for @healthDetails_rajKumarSharma.
  ///
  /// In en, this message translates to:
  /// **'राज कुमार शर्मा / Raj Kumar Sharma'**
  String get healthDetails_rajKumarSharma;

  /// No description provided for @healthDetails_thirtyFourYears.
  ///
  /// In en, this message translates to:
  /// **'34'**
  String get healthDetails_thirtyFourYears;

  /// No description provided for @healthDetails_male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get healthDetails_male;

  /// No description provided for @healthDetails_constructionWorker.
  ///
  /// In en, this message translates to:
  /// **'Construction Worker'**
  String get healthDetails_constructionWorker;

  /// No description provided for @healthDetails_phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'+91 9876543210'**
  String get healthDetails_phoneNumber;

  /// No description provided for @healthDetails_healthIdNumber.
  ///
  /// In en, this message translates to:
  /// **'AB-HA-2025-001234'**
  String get healthDetails_healthIdNumber;

  /// No description provided for @healthDetails_keralaConstructionLtd.
  ///
  /// In en, this message translates to:
  /// **'Kerala Construction Ltd.'**
  String get healthDetails_keralaConstructionLtd;

  /// No description provided for @healthDetails_bPositive.
  ///
  /// In en, this message translates to:
  /// **'B+'**
  String get healthDetails_bPositive;

  /// No description provided for @healthDetails_emergencyPhone.
  ///
  /// In en, this message translates to:
  /// **'+91 9876543211'**
  String get healthDetails_emergencyPhone;

  /// No description provided for @healthDetails_bpValue.
  ///
  /// In en, this message translates to:
  /// **'120/80 mmHg'**
  String get healthDetails_bpValue;

  /// No description provided for @healthDetails_pulseValue.
  ///
  /// In en, this message translates to:
  /// **'72 bpm'**
  String get healthDetails_pulseValue;

  /// No description provided for @healthDetails_tempValue.
  ///
  /// In en, this message translates to:
  /// **'98.6°F'**
  String get healthDetails_tempValue;

  /// No description provided for @healthDetails_oxygenValue.
  ///
  /// In en, this message translates to:
  /// **'98%'**
  String get healthDetails_oxygenValue;

  /// No description provided for @healthDetails_bmiValue.
  ///
  /// In en, this message translates to:
  /// **'24.5'**
  String get healthDetails_bmiValue;

  /// No description provided for @healthDetails_lastRecordedDate.
  ///
  /// In en, this message translates to:
  /// **'September 15, 2025'**
  String get healthDetails_lastRecordedDate;

  /// No description provided for @healthDetails_hypertension.
  ///
  /// In en, this message translates to:
  /// **'Hypertension'**
  String get healthDetails_hypertension;

  /// No description provided for @healthDetails_type2Diabetes.
  ///
  /// In en, this message translates to:
  /// **'Type 2 Diabetes'**
  String get healthDetails_type2Diabetes;

  /// No description provided for @healthDetails_penicillin.
  ///
  /// In en, this message translates to:
  /// **'Penicillin'**
  String get healthDetails_penicillin;

  /// No description provided for @healthDetails_dust.
  ///
  /// In en, this message translates to:
  /// **'Dust'**
  String get healthDetails_dust;

  /// No description provided for @healthDetails_heartDisease.
  ///
  /// In en, this message translates to:
  /// **'Heart Disease'**
  String get healthDetails_heartDisease;

  /// No description provided for @healthDetails_diabetes.
  ///
  /// In en, this message translates to:
  /// **'Diabetes'**
  String get healthDetails_diabetes;

  /// No description provided for @healthDetails_appendectomy2018.
  ///
  /// In en, this message translates to:
  /// **'Appendectomy (2018)'**
  String get healthDetails_appendectomy2018;

  /// No description provided for @healthDetails_metformin.
  ///
  /// In en, this message translates to:
  /// **'Metformin'**
  String get healthDetails_metformin;

  /// No description provided for @healthDetails_metforminDosage.
  ///
  /// In en, this message translates to:
  /// **'500mg'**
  String get healthDetails_metforminDosage;

  /// No description provided for @healthDetails_twiceDaily.
  ///
  /// In en, this message translates to:
  /// **'Twice daily'**
  String get healthDetails_twiceDaily;

  /// No description provided for @healthDetails_amlodipine.
  ///
  /// In en, this message translates to:
  /// **'Amlodipine'**
  String get healthDetails_amlodipine;

  /// No description provided for @healthDetails_amlodipineDosage.
  ///
  /// In en, this message translates to:
  /// **'5mg'**
  String get healthDetails_amlodipineDosage;

  /// No description provided for @healthDetails_onceDaily.
  ///
  /// In en, this message translates to:
  /// **'Once daily'**
  String get healthDetails_onceDaily;

  /// No description provided for @healthDetails_covidCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed (Boosted)'**
  String get healthDetails_covidCompleted;

  /// No description provided for @healthDetails_tetanusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated (2023)'**
  String get healthDetails_tetanusUpdated;

  /// No description provided for @healthDetails_hepatitisCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get healthDetails_hepatitisCompleted;

  /// No description provided for @healthDetails_covid19.
  ///
  /// In en, this message translates to:
  /// **'COVID-19'**
  String get healthDetails_covid19;

  /// No description provided for @healthDetails_tetanus.
  ///
  /// In en, this message translates to:
  /// **'Tetanus'**
  String get healthDetails_tetanus;

  /// No description provided for @healthDetails_hepatitisB.
  ///
  /// In en, this message translates to:
  /// **'Hepatitis B'**
  String get healthDetails_hepatitisB;

  /// No description provided for @healthDetails_no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get healthDetails_no;

  /// No description provided for @healthDetails_occasional.
  ///
  /// In en, this message translates to:
  /// **'Occasional'**
  String get healthDetails_occasional;

  /// No description provided for @healthDetails_dustHeavyLabor.
  ///
  /// In en, this message translates to:
  /// **'Dust, Heavy Labor'**
  String get healthDetails_dustHeavyLabor;

  /// No description provided for @healthDetails_pmJay.
  ///
  /// In en, this message translates to:
  /// **'PM-JAY'**
  String get healthDetails_pmJay;

  /// No description provided for @healthDetails_pmjayId.
  ///
  /// In en, this message translates to:
  /// **'PMJAY123456789'**
  String get healthDetails_pmjayId;

  /// No description provided for @healthDetails_awaz.
  ///
  /// In en, this message translates to:
  /// **'AWAZ'**
  String get healthDetails_awaz;

  /// No description provided for @healthDetails_awazId.
  ///
  /// In en, this message translates to:
  /// **'AWZ987654321'**
  String get healthDetails_awazId;

  /// No description provided for @healthDetails_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get healthDetails_active;

  /// No description provided for @healthDetails_bloodTestReport.
  ///
  /// In en, this message translates to:
  /// **'Blood Test Report'**
  String get healthDetails_bloodTestReport;

  /// No description provided for @healthDetails_september10.
  ///
  /// In en, this message translates to:
  /// **'September 10, 2025'**
  String get healthDetails_september10;

  /// No description provided for @healthDetails_normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get healthDetails_normal;

  /// No description provided for @healthDetails_chestXRay.
  ///
  /// In en, this message translates to:
  /// **'Chest X-Ray'**
  String get healthDetails_chestXRay;

  /// No description provided for @healthDetails_august15.
  ///
  /// In en, this message translates to:
  /// **'August 15, 2025'**
  String get healthDetails_august15;

  /// No description provided for @healthDetails_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get healthDetails_clear;

  /// No description provided for @healthDetails_ecgReport.
  ///
  /// In en, this message translates to:
  /// **'ECG Report'**
  String get healthDetails_ecgReport;

  /// No description provided for @healthDetails_july20.
  ///
  /// In en, this message translates to:
  /// **'July 20, 2025'**
  String get healthDetails_july20;

  /// No description provided for @healthDetails_normalSinusRhythm.
  ///
  /// In en, this message translates to:
  /// **'Normal Sinus Rhythm'**
  String get healthDetails_normalSinusRhythm;

  /// No description provided for @main_keris.
  ///
  /// In en, this message translates to:
  /// **'KERIS'**
  String get main_keris;

  /// No description provided for @main_schemes.
  ///
  /// In en, this message translates to:
  /// **'Schemes'**
  String get main_schemes;

  /// No description provided for @main_camps.
  ///
  /// In en, this message translates to:
  /// **'Camps'**
  String get main_camps;

  /// No description provided for @main_chatbot.
  ///
  /// In en, this message translates to:
  /// **'Chatbot'**
  String get main_chatbot;

  /// No description provided for @main_profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get main_profile;

  /// No description provided for @main_healthCamps.
  ///
  /// In en, this message translates to:
  /// **'Health Camps'**
  String get main_healthCamps;

  /// No description provided for @main_aiAssistent.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get main_aiAssistent;

  /// No description provided for @main_ambassadors.
  ///
  /// In en, this message translates to:
  /// **'Ambassadors'**
  String get main_ambassadors;

  /// No description provided for @main_chooseYourLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Language'**
  String get main_chooseYourLanguage;

  /// No description provided for @main_chooseYourLanguageHindi.
  ///
  /// In en, this message translates to:
  /// **'अपनी भाषा चुनें'**
  String get main_chooseYourLanguageHindi;

  /// No description provided for @main_hindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get main_hindi;

  /// No description provided for @main_tamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get main_tamil;

  /// No description provided for @main_assamese.
  ///
  /// In en, this message translates to:
  /// **'Assamese'**
  String get main_assamese;

  /// No description provided for @main_malayalam.
  ///
  /// In en, this message translates to:
  /// **'Malayalam'**
  String get main_malayalam;

  /// No description provided for @main_english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get main_english;

  /// No description provided for @main_hindiNative.
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get main_hindiNative;

  /// No description provided for @main_tamilNative.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get main_tamilNative;

  /// No description provided for @main_assameseNative.
  ///
  /// In en, this message translates to:
  /// **'অসমীয়া'**
  String get main_assameseNative;

  /// No description provided for @main_malayalamNative.
  ///
  /// In en, this message translates to:
  /// **'മലയാളം'**
  String get main_malayalamNative;

  /// No description provided for @main_englishNative.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get main_englishNative;

  /// No description provided for @main_kerisFullName.
  ///
  /// In en, this message translates to:
  /// **'Kerala Health Initiative System'**
  String get main_kerisFullName;

  /// No description provided for @main_connectingCommunities.
  ///
  /// In en, this message translates to:
  /// **'🏥 Connecting Communities with Healthcare'**
  String get main_connectingCommunities;

  /// No description provided for @main_findNearbyCamps.
  ///
  /// In en, this message translates to:
  /// **'Find Nearby Camps'**
  String get main_findNearbyCamps;

  /// No description provided for @main_chatWithAi.
  ///
  /// In en, this message translates to:
  /// **'Chat with AI'**
  String get main_chatWithAi;

  /// No description provided for @main_healthImpact.
  ///
  /// In en, this message translates to:
  /// **'Health Impact'**
  String get main_healthImpact;

  /// No description provided for @main_activeCamps.
  ///
  /// In en, this message translates to:
  /// **'50+'**
  String get main_activeCamps;

  /// No description provided for @main_activeCampsLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Camps'**
  String get main_activeCampsLabel;

  /// No description provided for @main_peopleServed.
  ///
  /// In en, this message translates to:
  /// **'People Served'**
  String get main_peopleServed;

  /// No description provided for @main_support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get main_support;

  /// No description provided for @main_tenKPlusPeople.
  ///
  /// In en, this message translates to:
  /// **'10K+'**
  String get main_tenKPlusPeople;

  /// No description provided for @main_twentyFourSeven.
  ///
  /// In en, this message translates to:
  /// **'24/7'**
  String get main_twentyFourSeven;

  /// No description provided for @main_keralaHealthInitiative.
  ///
  /// In en, this message translates to:
  /// **'Kerala Health Initiative'**
  String get main_keralaHealthInitiative;

  /// No description provided for @main_healthProfileOpeningSoon.
  ///
  /// In en, this message translates to:
  /// **'Health Profile - Opening Soon!'**
  String get main_healthProfileOpeningSoon;

  /// No description provided for @main_aiAssistantComingSoon.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant - Coming Soon!'**
  String get main_aiAssistantComingSoon;

  /// No description provided for @main_chatbotComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Chatbot - Coming Soon!'**
  String get main_chatbotComingSoon;

  /// No description provided for @main_comingSoon.
  ///
  /// In en, this message translates to:
  /// **'- Coming Soon!'**
  String get main_comingSoon;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
