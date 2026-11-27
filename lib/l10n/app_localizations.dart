// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'package:flutter/widgets.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale);

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
  ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  String get appTitle;
  String get splashGetStarted;
  String get splashLogIn;
  String get onboardingWelcomeTitle;
  String get onboardingWelcomeSubtitle;
  String get onboardingStart;
  String get onboardingGoalTitle;
  String get onboardingGoalSubtitle;
  String get goalLoseWeight;
  String get goalLoseWeightSub;
  String get goalMaintain;
  String get goalMaintainSub;
  String get goalGainMuscle;
  String get goalGainMuscleSub;
  String get onboardingProfileTitle;
  String get profileWeight;
  String get profileHeight;
  String get profileActivity;
  String get activitySedentary;
  String get activityLight;
  String get activityModerate;
  String get activityHigh;
  String get onboardingModeTitle;
  String get onboardingModeSubtitle;
  String get modeLight;
  String get modeLightSub;
  String get modeDark;
  String get modeDarkSub;
  String get onboardingFinish;
  String get navHome;
  String get navLog;
  String get navCoach;
  String get navProfile;
  String get homeToday;
  String get homeWeeklyPerf;
  String get homeWeeklyBudget;
  String get homeRemainingBudget;
  String get homeActivityBonus;
  String get homeSpent;
  String get homeAddMeal;
  String get homeQuickScan;
  String get homeQuickActions;
  String get homeTodayMeals;
  String get homeViewAll;
  String get homeViewDetails;
  String get homeMorningGreeting;
  String get homeAfternoonGreeting;
  String get homeEveningGreeting;
  String get homeMorningSubGreeting;
  String get homeAfternoonSubGreeting;
  String get homeEveningSubGreeting;
  String get homeCoachTipLight;
  String get homeCoachTipDark;
  String get dashboardCalories;
  String get dashboardProteins;
  String get dashboardCarbs;
  String get dashboardFat;
  String get dashboardRemaining;
  String get dashboardScan;
  String get mealBreakfast;
  String get mealLunch;
  String get mealDinner;
  String get mealSnack;
  String get addMealTitle;
  String get addMealSearchHint;
  String get addMealTypeSearch;
  String get addMealNoResult;
  String get addMealAdded;
  String get addMealTabSearch;
  String get addMealTabRecent;
  String get addMealTabFavorite;
  String get addMealTabBarcode;
  String get addMealTabPhoto;
  String get barcodeTitle;
  String get barcodeSubtitle;
  String get barcodeDetected;
  String get barcodeAddButton;
  String get barcodeUnknown;
  String get barcodeError;
  String get coachTitle;
  String get coachSatiety;
  String get coachPerformance;
  String get coachSubtitle;
  String get coachInputHint;
  String get coachGenerate;
  String get coachViewRecipe;
  String get coachSave;
  String get coachWelcome;
  String get coachAskHint;
  String get coachQuickSuggestions;
  String get coachNewConversation;
  String get coachErrorReply;
  String get coachAiActive;
  String get fridgeScanTitle;
  String get fridgeScanSubtitle;
  String get fridgeScanButton;
  String get fridgeScanEmpty;
  String get fridgeScanResults;
  String get fridgeScanAntiWaste;
  String get fridgeScanTakePhoto;
  String get fridgeScanDetectText;
  String get fridgeScanRescan;
  String get fridgeScanDetected;
  String get fridgeScanSavings;
  String get fridgeScanSavingsAmount;
  String get fridgeScanSavingsText;
  String get fridgeScanAnalysisComplete;
  String get fridgeScanCameraError;
  String get marketLensTitle;
  String get marketLensScanning;
  String get marketLensSubtitle;
  String get marketLensOpenCamera;
  String get marketLensNoFood;
  String get marketLensResults;
  String get marketLensConfidenceHigh;
  String get marketLensConfidenceMedium;
  String get marketLensConfidenceLow;
  String get marketLensAddToLog;
  String get marketLensScanCamera;
  String get marketLensFromGallery;
  String get marketLensDemoMode;
  String get marketLensPointProduct;
  String get marketLensInfoBanner;
  String get marketLensAnalyzing;
  String get marketLensAnalyzingProduct;
  String get marketLensAnalyzingWait;
  String get marketLensScanAnother;
  String get marketLensExcellent;
  String get marketLensCorrect;
  String get marketLensAvoid;
  String get marketLensPros;
  String get marketLensCons;
  String get marketLensUnknownProduct;
  String get paywallTitle;
  String get paywallBenefits;
  String get paywallButton;
  String get paywallRestore;
  String get paywallNoSubscription;
  String get profileTitle;
  String get profileLanguage;
  String get profilePrivacy;
  String get profileSubscription;
  String get profileGoalsSection;
  String get profileMainGoal;
  String get profileCaloriesDay;
  String get profileMacroTargets;
  String get profileAccountSection;
  String get profileDataSection;
  String get profileDeleteData;
  String get profileDeleteIrreversible;
  String get profileDeleteConfirmTitle;
  String get profileDeleteConfirmText;
  String get profileLogoutTitle;
  String get profileLogoutText;
  String get profileLogoutButton;
  String get profileLoginButton;
  String get profileLoginSubtitle;
  String get profileModeSatiety;
  String get profileModePerformance;
  String get profileGoalLoseWeight;
  String get profileGoalGainMuscle;
  String get profileGoalMaintain;
  String get profileGoalEditTitle;
  String get profileGoalLoseWeightOption;
  String get profileGoalLoseWeightSub;
  String get profileGoalGainMuscleOption;
  String get profileGoalGainMuscleSub;
  String get profileGoalMaintainOption;
  String get profileGoalMaintainSub;
  String get profileDefaultUser;
  String get profileUpgradePlus;
  String get profileUpgradeSubtitle;
  String get profileVersion;
  String get profileFeatureInDev;
  String get logTitle;
  String get logToday;
  String get logYesterday;
  String get logRemainingLabel;
  String get logAddButton;
  String logNoMealForSlot(String slot);
  String get logAddFoodPrompt;
  String get logDeleteTitle;
  String logDeleteMessage(String name);
  String get logRecents;
  String get dialogCancel;
  String get dialogSave;
  String get dialogDelete;
  String dialogEditTitle(String field);
  String get dialogNewValue;
  String dialogNewField(String field);
  String get authWelcomeBack;
  String get authCreateAccount;
  String get authEmail;
  String get authPassword;
  String get authLoginButton;
  String get authSignupButton;
  String get authNoAccount;
  String get authHasAccount;
  String get authError;
  String get weeklyBankingTitle;
  String get weeklyBankingDailyTarget;
  String get weeklyBankingWeeklyTarget;
  String get weeklyBankingRemaining;
  String get weeklyBankingConsumed;
  String get weeklyBankingDayDetails;
  String errorGeneric(String message);
  String get errorNetwork;
  String get errorNotConnected;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return _lookupAppLocalizations(locale);
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

Future<AppLocalizations> _lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'fr':
      return Future.value(AppLocalizationsFr());
    case 'en':
    default:
      return Future.value(AppLocalizationsEn());
  }
}
