// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'KALI';
  @override
  String get splashGetStarted => 'Get Started';
  @override
  String get splashLogIn => 'Log In';
  @override
  String get onboardingWelcomeTitle => 'Welcome to KALI';
  @override
  String get onboardingWelcomeSubtitle => 'Don\'t count. Just live.\nAI-powered nutrition.';
  @override
  String get onboardingStart => 'Start';
  @override
  String get onboardingGoalTitle => 'What is your goal?';
  @override
  String get onboardingGoalSubtitle => 'No judgment, just precision.';
  @override
  String get goalLoseWeight => 'Lose Weight';
  @override
  String get goalLoseWeightSub => 'Get back in shape';
  @override
  String get goalMaintain => 'Maintain';
  @override
  String get goalMaintainSub => 'Stay on track';
  @override
  String get goalGainMuscle => 'Gain Muscle';
  @override
  String get goalGainMuscleSub => 'Build strength';
  @override
  String get onboardingProfileTitle => 'About You';
  @override
  String get profileWeight => 'Current Weight';
  @override
  String get profileHeight => 'Height';
  @override
  String get profileActivity => 'Activity';
  @override
  String get activitySedentary => 'Sedentary';
  @override
  String get activityLight => 'Lightly Active';
  @override
  String get activityModerate => 'Moderate';
  @override
  String get activityHigh => 'Very Active';
  @override
  String get onboardingModeTitle => 'Your KALI Mode';
  @override
  String get onboardingModeSubtitle => 'Interface adapts to your goal.';
  @override
  String get modeLight => 'LIGHT Mode';
  @override
  String get modeLightSub => 'Loss • Calm • Flexibility';
  @override
  String get modeDark => 'DARK Mode';
  @override
  String get modeDarkSub => 'Mass • Energy • Performance';
  @override
  String get onboardingFinish => 'Let\'s Go!';
  @override
  String get navHome => 'Home';
  @override
  String get navLog => 'Journal';
  @override
  String get navCoach => 'Coach';
  @override
  String get navProfile => 'Profile';
  @override
  String get homeToday => 'Today';
  @override
  String get homeWeeklyPerf => 'Weekly Performance';
  @override
  String get homeWeeklyBudget => 'Weekly Budget';
  @override
  String get homeRemainingBudget => 'Remaining Budget';
  @override
  String get homeActivityBonus => 'Activity Bonus';
  @override
  String get homeSpent => 'Spent';
  @override
  String get homeAddMeal => 'Add Meal';
  @override
  String get homeQuickScan => 'Quick Scan';
  @override
  String get homeQuickActions => 'QUICK ACTIONS';
  @override
  String get homeTodayMeals => 'TODAY\'S MEALS';
  @override
  String get homeViewAll => 'View all';
  @override
  String get homeViewDetails => 'View details';
  @override
  String get homeMorningGreeting => 'Good morning';
  @override
  String get homeAfternoonGreeting => 'Good afternoon';
  @override
  String get homeEveningGreeting => 'Good evening';
  @override
  String get homeMorningSubGreeting => 'Let\'s get this day started! 🔥';
  @override
  String get homeAfternoonSubGreeting => 'Keep the momentum going! 💪';
  @override
  String get homeEveningSubGreeting => 'Great session today! ⚡';
  @override
  String get homeCoachTipLight => '🌿 Breakfast protein reduces cravings by 30%.';
  @override
  String get homeCoachTipDark => '⚡ Muscle recovery needs 1.6g protein/kg/day.';
  @override
  String get dashboardCalories => 'Calories';
  @override
  String get dashboardProteins => 'Proteins';
  @override
  String get dashboardCarbs => 'Carbs';
  @override
  String get dashboardFat => 'Fats';
  @override
  String get dashboardRemaining => 'Remaining';
  @override
  String get dashboardScan => 'Scan';
  @override
  String get mealBreakfast => 'Breakfast';
  @override
  String get mealLunch => 'Lunch';
  @override
  String get mealDinner => 'Dinner';
  @override
  String get mealSnack => 'Snack';
  @override
  String get addMealTitle => 'Add Meal';
  @override
  String get addMealSearchHint => 'Search food (e.g., apple)...';
  @override
  String get addMealTypeSearch => 'Type to search';
  @override
  String get addMealNoResult => 'No results';
  @override
  String get addMealAdded => 'Meal added!';
  @override
  String get addMealTabSearch => 'Search';
  @override
  String get addMealTabRecent => 'Recents';
  @override
  String get addMealTabFavorite => 'Favorites';
  @override
  String get addMealTabBarcode => 'Barcode';
  @override
  String get addMealTabPhoto => 'Photo';
  @override
  String get barcodeTitle => 'Scan a Barcode';
  @override
  String get barcodeSubtitle => 'Free and unlimited';
  @override
  String get barcodeDetected => 'Product Detected';
  @override
  String get barcodeAddButton => 'Add (100g)';
  @override
  String get barcodeUnknown => 'Unknown Product';
  @override
  String get barcodeError => 'Network error or product not found.';
  @override
  String get coachTitle => 'Smart Cooking Coach';
  @override
  String get coachSatiety => 'Satiety Recipes';
  @override
  String get coachPerformance => 'Performance Recipes';
  @override
  String get coachSubtitle => 'Tell me your ingredients, I create recipes.';
  @override
  String get coachInputHint => 'Ex: chicken, rice, broccoli...';
  @override
  String get coachGenerate => 'Generate Recipes';
  @override
  String get coachViewRecipe => 'View Recipe';
  @override
  String get coachSave => 'Save';
  @override
  String get coachWelcome => '👋 Hello! I\'m **KALI Coach**, your AI nutrition assistant.\n\nI know your profile and today\'s macros. How can I help?';
  @override
  String get coachAskHint => 'Ask your question...';
  @override
  String get coachQuickSuggestions => 'Quick suggestions';
  @override
  String get coachNewConversation => 'New conversation';
  @override
  String get coachErrorReply => '⚠️ Connection temporarily unavailable. Please try again.';
  @override
  String get coachAiActive => 'AI active · Context loaded';
  @override
  String get fridgeScanTitle => 'Fridge Scan';
  @override
  String get fridgeScanSubtitle => 'What\'s in your fridge?';
  @override
  String get fridgeScanButton => 'Scan Fridge';
  @override
  String get fridgeScanEmpty => 'Your fridge looks empty!';
  @override
  String get fridgeScanResults => 'Fridge Inventory';
  @override
  String get fridgeScanAntiWaste => 'Anti-Waste Fridge';
  @override
  String get fridgeScanTakePhoto => 'Take a photo of your fridge';
  @override
  String get fridgeScanDetectText => 'KALI will detect ingredients and suggest\nanti-waste recipes';
  @override
  String get fridgeScanRescan => 'Re-scan';
  @override
  String get fridgeScanDetected => '🥗 Detected items';
  @override
  String get fridgeScanSavings => '💰 Estimated savings';
  @override
  String get fridgeScanSavingsAmount => '~€15';
  @override
  String get fridgeScanSavingsText => 'potential savings\nthis week';
  @override
  String get fridgeScanAnalysisComplete => 'Analysis complete!';
  @override
  String get fridgeScanCameraError => 'Camera error. Try from gallery.';
  @override
  String get marketLensTitle => 'Market Lens';
  @override
  String get marketLensScanning => 'Analyzing...';
  @override
  String get marketLensSubtitle => 'Snap your meal\nto get macros instantly';
  @override
  String get marketLensOpenCamera => 'Open Camera';
  @override
  String get marketLensNoFood => 'No food detected';
  @override
  String get marketLensResults => 'Market Lens Results';
  @override
  String get marketLensConfidenceHigh => 'High Confidence';
  @override
  String get marketLensConfidenceMedium => 'Medium Confidence';
  @override
  String get marketLensConfidenceLow => 'Low Confidence';
  @override
  String get marketLensAddToLog => 'Add to Log';
  @override
  String get marketLensScanCamera => 'Scan with camera';
  @override
  String get marketLensFromGallery => 'Choose from gallery';
  @override
  String get marketLensDemoMode => 'Demo mode (simulator)';
  @override
  String get marketLensPointProduct => 'Point at the product\nor its barcode';
  @override
  String get marketLensInfoBanner => 'KALI analyzes nutritional quality and gives you a personalized score based on your goal.';
  @override
  String get marketLensAnalyzing => 'Analysis in progress...';
  @override
  String get marketLensAnalyzingProduct => 'KALI is analyzing product quality';
  @override
  String get marketLensAnalyzingWait => 'This takes a few seconds';
  @override
  String get marketLensScanAnother => 'Scan another product';
  @override
  String get marketLensExcellent => 'Excellent choice!';
  @override
  String get marketLensCorrect => 'Decent choice';
  @override
  String get marketLensAvoid => 'Best avoided';
  @override
  String get marketLensPros => '✅ Strengths';
  @override
  String get marketLensCons => '⚠️ Weaknesses';
  @override
  String get marketLensUnknownProduct => 'Unknown Product';
  @override
  String get paywallTitle => 'Unlock KALI+';
  @override
  String get paywallBenefits => 'Unlimited scans, Advanced coaching, Ad-free';
  @override
  String get paywallButton => 'Subscribe for €9.99/mo';
  @override
  String get paywallRestore => 'Restore Purchase';
  @override
  String get paywallNoSubscription => 'No active subscription to restore.';
  @override
  String get profileTitle => 'Profile';
  @override
  String get profileLanguage => 'Language';
  @override
  String get profilePrivacy => 'Privacy';
  @override
  String get profileSubscription => 'Subscription';
  @override
  String get profileGoalsSection => 'Goals & Measurements';
  @override
  String get profileMainGoal => 'Main Goal';
  @override
  String get profileCaloriesDay => 'Calories / day';
  @override
  String get profileMacroTargets => 'Target Macros';
  @override
  String get profileAccountSection => 'Account';
  @override
  String get profileDataSection => 'Data';
  @override
  String get profileDeleteData => 'Delete my data';
  @override
  String get profileDeleteIrreversible => 'Irreversible';
  @override
  String get profileDeleteConfirmTitle => 'Delete my data?';
  @override
  String get profileDeleteConfirmText => '⚠️ This action is irreversible. All your meals, goals, and data will be permanently deleted.';
  @override
  String get profileLogoutTitle => 'Log out?';
  @override
  String get profileLogoutText => 'You will be redirected to the home screen. Your data is saved.';
  @override
  String get profileLogoutButton => 'Log Out';
  @override
  String get profileLoginButton => 'Log In / Sign Up';
  @override
  String get profileLoginSubtitle => 'Save your data';
  @override
  String get profileModeSatiety => '🌿 Satiety Mode';
  @override
  String get profileModePerformance => '🔥 Performance Mode';
  @override
  String get profileGoalLoseWeight => 'Weight Loss 🌿';
  @override
  String get profileGoalGainMuscle => 'Muscle Gain 💪';
  @override
  String get profileGoalMaintain => 'Maintenance ⚖️';
  @override
  String get profileGoalEditTitle => 'Main Goal';
  @override
  String get profileGoalLoseWeightOption => 'Lose Weight';
  @override
  String get profileGoalLoseWeightSub => 'Calorie deficit · Satiety mode';
  @override
  String get profileGoalGainMuscleOption => 'Gain Muscle';
  @override
  String get profileGoalGainMuscleSub => 'Calorie surplus · Performance mode';
  @override
  String get profileGoalMaintainOption => 'Maintain';
  @override
  String get profileGoalMaintainSub => 'Calorie balance';
  @override
  String get profileDefaultUser => 'KALI User';
  @override
  String get profileUpgradePlus => 'Upgrade to KALI+';
  @override
  String get profileUpgradeSubtitle => '7 days free · Unlimited features';
  @override
  String get profileVersion => 'KALI v1.0.0 · Made with ❤️';
  @override
  String get profileFeatureInDev => 'Feature under development.';
  @override
  String get logTitle => 'Journal';
  @override
  String get logToday => 'Today';
  @override
  String get logYesterday => 'Yesterday';
  @override
  String get logRemainingLabel => 'remaining';
  @override
  String get logAddButton => 'Add';
  @override
  String logNoMealForSlot(String slot) => 'No meal for $slot';
  @override
  String get logAddFoodPrompt => 'Tap + to add a food item';
  @override
  String get logDeleteTitle => 'Delete';
  @override
  String logDeleteMessage(String name) => 'Delete "$name"?';
  @override
  String get logRecents => 'Recents';
  @override
  String get dialogCancel => 'Cancel';
  @override
  String get dialogSave => 'Save';
  @override
  String get dialogDelete => 'Delete';
  @override
  String dialogEditTitle(String field) => 'Edit: $field';
  @override
  String get dialogNewValue => 'New value';
  @override
  String dialogNewField(String field) => 'New $field';
  @override
  String get authWelcomeBack => '👋 Welcome back!';
  @override
  String get authCreateAccount => '✨ Create an account';
  @override
  String get authEmail => 'Email';
  @override
  String get authPassword => 'Password';
  @override
  String get authLoginButton => 'Log In';
  @override
  String get authSignupButton => 'Sign Up';
  @override
  String get authNoAccount => 'No account? Sign Up';
  @override
  String get authHasAccount => 'Already have an account? Log In';
  @override
  String get authError => 'Invalid credentials. Please try again.';
  @override
  String get weeklyBankingTitle => 'Weekly Banking';
  @override
  String get weeklyBankingDailyTarget => 'Daily Target';
  @override
  String get weeklyBankingWeeklyTarget => 'Weekly Target';
  @override
  String get weeklyBankingRemaining => 'Remaining';
  @override
  String get weeklyBankingConsumed => 'Consumed';
  @override
  String get weeklyBankingDayDetails => 'Day Details';
  @override
  String errorGeneric(String message) => 'Error: $message';
  @override
  String get errorNetwork => 'Network error';
  @override
  String get errorNotConnected => 'Not connected';
}
