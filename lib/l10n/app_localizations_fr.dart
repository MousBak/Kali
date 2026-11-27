// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'KALI';
  @override
  String get splashGetStarted => 'Commencer';
  @override
  String get splashLogIn => 'Se connecter';
  @override
  String get onboardingWelcomeTitle => 'Bienvenue sur KALI';
  @override
  String get onboardingWelcomeSubtitle => 'Ne comptez plus. Vivez.\nL\'IA qui pilote votre nutrition.';
  @override
  String get onboardingStart => 'Commencer';
  @override
  String get onboardingGoalTitle => 'Quel est votre objectif ?';
  @override
  String get onboardingGoalSubtitle => 'Pas de jugement, juste de la précision.';
  @override
  String get goalLoseWeight => 'Perdre du poids';
  @override
  String get goalLoseWeightSub => 'Retrouver la forme';
  @override
  String get goalMaintain => 'Maintien';
  @override
  String get goalMaintainSub => 'Garder le cap';
  @override
  String get goalGainMuscle => 'Prise de masse';
  @override
  String get goalGainMuscleSub => 'Construire du muscle';
  @override
  String get onboardingProfileTitle => 'À propos de vous';
  @override
  String get profileWeight => 'Poids actuel';
  @override
  String get profileHeight => 'Taille';
  @override
  String get profileActivity => 'Activité';
  @override
  String get activitySedentary => 'Sédentaire';
  @override
  String get activityLight => 'Légèrement actif';
  @override
  String get activityModerate => 'Modéré';
  @override
  String get activityHigh => 'Très actif';
  @override
  String get onboardingModeTitle => 'Votre mode KALI';
  @override
  String get onboardingModeSubtitle => 'L\'interface s\'adapte à votre objectif.';
  @override
  String get modeLight => 'Mode LIGHT';
  @override
  String get modeLightSub => 'Perte • Apaisant • Flexibilité';
  @override
  String get modeDark => 'Mode DARK';
  @override
  String get modeDarkSub => 'Masse • Énergie • Performance';
  @override
  String get onboardingFinish => 'C\'est parti !';
  @override
  String get navHome => 'Accueil';
  @override
  String get navLog => 'Journal';
  @override
  String get navCoach => 'Coach';
  @override
  String get navProfile => 'Profil';
  @override
  String get homeToday => 'Aujourd\'hui';
  @override
  String get homeWeeklyPerf => 'Performance Hebdo';
  @override
  String get homeWeeklyBudget => 'Budget Hebdo';
  @override
  String get homeRemainingBudget => 'Budget Restant';
  @override
  String get homeActivityBonus => 'Bonus Activité';
  @override
  String get homeSpent => 'Dépensé';
  @override
  String get homeAddMeal => 'Ajouter un repas';
  @override
  String get homeQuickScan => 'Scan Rapide';
  @override
  String get homeQuickActions => 'ACTIVITÉS RAPIDES';
  @override
  String get homeTodayMeals => 'REPAS DU JOUR';
  @override
  String get homeViewAll => 'Voir tout';
  @override
  String get homeViewDetails => 'Voir détails';
  @override
  String get homeMorningGreeting => 'Bonjour';
  @override
  String get homeAfternoonGreeting => 'Bon après-midi';
  @override
  String get homeEveningGreeting => 'Bonsoir';
  @override
  String get homeMorningSubGreeting => 'On attaque la journée ! 🔥';
  @override
  String get homeAfternoonSubGreeting => 'On garde le rythme ! 💪';
  @override
  String get homeEveningSubGreeting => 'Belle session aujourd\'hui ! ⚡';
  @override
  String get homeCoachTipLight => '🌿 Un petit-déj protéiné réduit les fringales de 30%.';
  @override
  String get homeCoachTipDark => '⚡ La récupération musculaire nécessite 1.6g de protéines/kg/jour.';
  @override
  String get dashboardCalories => 'Calories';
  @override
  String get dashboardProteins => 'Protéines';
  @override
  String get dashboardCarbs => 'Glucides';
  @override
  String get dashboardFat => 'Lipides';
  @override
  String get dashboardRemaining => 'Restant';
  @override
  String get dashboardScan => 'Scanner';
  @override
  String get mealBreakfast => 'Petit-déj';
  @override
  String get mealLunch => 'Déjeuner';
  @override
  String get mealDinner => 'Dîner';
  @override
  String get mealSnack => 'Snack';
  @override
  String get addMealTitle => 'Ajouter un repas';
  @override
  String get addMealSearchHint => 'Chercher un aliment (ex: pomme)...';
  @override
  String get addMealTypeSearch => 'Tapez pour chercher';
  @override
  String get addMealNoResult => 'Aucun résultat';
  @override
  String get addMealAdded => 'Repas ajouté !';
  @override
  String get addMealTabSearch => 'Recherche';
  @override
  String get addMealTabRecent => 'Récents';
  @override
  String get addMealTabFavorite => 'Favoris';
  @override
  String get addMealTabBarcode => 'Code-barres';
  @override
  String get addMealTabPhoto => 'Photo';
  @override
  String get barcodeTitle => 'Scanner un code-barres';
  @override
  String get barcodeSubtitle => 'Gratuit et illimité';
  @override
  String get barcodeDetected => 'Produit détecté';
  @override
  String get barcodeAddButton => 'Ajouter (100g)';
  @override
  String get barcodeUnknown => 'Produit inconnu';
  @override
  String get barcodeError => 'Erreur réseau ou produit introuvable.';
  @override
  String get coachTitle => 'Smart Cooking Coach';
  @override
  String get coachSatiety => 'Recettes satiété';
  @override
  String get coachPerformance => 'Recettes performance';
  @override
  String get coachSubtitle => 'Dites-moi vos ingrédients, je crée vos recettes.';
  @override
  String get coachInputHint => 'Ex: poulet, riz, brocoli...';
  @override
  String get coachGenerate => 'Générer des recettes';
  @override
  String get coachViewRecipe => 'Voir recette';
  @override
  String get coachSave => 'Sauvegarder';
  @override
  String get coachWelcome => '👋 Salut ! Je suis **KALI Coach**, ton assistant nutrition IA.\n\nJe connais ton profil et tes macros du jour. Comment je peux t\'aider ?';
  @override
  String get coachAskHint => 'Pose ta question...';
  @override
  String get coachQuickSuggestions => 'Suggestions rapides';
  @override
  String get coachNewConversation => 'Nouvelle conversation';
  @override
  String get coachErrorReply => '⚠️ Connexion temporairement indisponible. Réessayez.';
  @override
  String get coachAiActive => 'IA active · Contexte chargé';
  @override
  String get fridgeScanTitle => 'Scan Frigo';
  @override
  String get fridgeScanSubtitle => 'Qu\'y a-t-il dans votre frigo ?';
  @override
  String get fridgeScanButton => 'Scanner le Frigo';
  @override
  String get fridgeScanEmpty => 'Votre frigo semble vide !';
  @override
  String get fridgeScanResults => 'Inventaire Frigo';
  @override
  String get fridgeScanAntiWaste => 'Frigo Anti-gaspi';
  @override
  String get fridgeScanTakePhoto => 'Photographiez votre frigo';
  @override
  String get fridgeScanDetectText => 'KALI détectera les aliments et vous proposera\ndes recettes anti-gaspi';
  @override
  String get fridgeScanRescan => 'Re-scanner';
  @override
  String get fridgeScanDetected => '🥗 Aliments détectés';
  @override
  String get fridgeScanSavings => '💰 Économies estimées';
  @override
  String get fridgeScanSavingsAmount => '~15€';
  @override
  String get fridgeScanSavingsText => 'd\'économies potentielles\ncette semaine';
  @override
  String get fridgeScanAnalysisComplete => 'Analyse terminée !';
  @override
  String get fridgeScanCameraError => 'Erreur caméra. Essayez depuis la galerie.';
  @override
  String get marketLensTitle => 'Market Lens';
  @override
  String get marketLensScanning => 'Analyse en cours...';
  @override
  String get marketLensSubtitle => 'Prenez en photo votre plat\npour obtenir les macros instantanément';
  @override
  String get marketLensOpenCamera => 'Ouvrir la caméra';
  @override
  String get marketLensNoFood => 'Aucun aliment détecté';
  @override
  String get marketLensResults => 'Résultats Market Lens';
  @override
  String get marketLensConfidenceHigh => 'Confiance Élevée';
  @override
  String get marketLensConfidenceMedium => 'Confiance Moyenne';
  @override
  String get marketLensConfidenceLow => 'Confiance Faible';
  @override
  String get marketLensAddToLog => 'Ajouter au Journal';
  @override
  String get marketLensScanCamera => 'Scanner avec caméra';
  @override
  String get marketLensFromGallery => 'Choisir depuis la galerie';
  @override
  String get marketLensDemoMode => 'Mode démo (simulateur)';
  @override
  String get marketLensPointProduct => 'Pointez le produit\nou son code-barres';
  @override
  String get marketLensInfoBanner => 'KALI analyse la qualité nutritionnelle et vous donne un score personnalisé selon votre objectif.';
  @override
  String get marketLensAnalyzing => 'Analyse en cours...';
  @override
  String get marketLensAnalyzingProduct => 'KALI analyse la qualité du produit';
  @override
  String get marketLensAnalyzingWait => 'Cela prend quelques secondes';
  @override
  String get marketLensScanAnother => 'Scanner un autre produit';
  @override
  String get marketLensExcellent => 'Excellent choix !';
  @override
  String get marketLensCorrect => 'Choix correct';
  @override
  String get marketLensAvoid => 'À éviter';
  @override
  String get marketLensPros => '✅ Points forts';
  @override
  String get marketLensCons => '⚠️ Points faibles';
  @override
  String get marketLensUnknownProduct => 'Produit Inconnu';
  @override
  String get paywallTitle => 'Débloquez KALI+';
  @override
  String get paywallBenefits => 'Scans illimités, Coaching avancé, Sans pub';
  @override
  String get paywallButton => 'S\'abonner pour 9,99€/mois';
  @override
  String get paywallRestore => 'Restaurer l\'achat';
  @override
  String get paywallNoSubscription => 'Aucun abonnement actif à restaurer.';
  @override
  String get profileTitle => 'Profil';
  @override
  String get profileLanguage => 'Langue';
  @override
  String get profilePrivacy => 'Confidentialité';
  @override
  String get profileSubscription => 'Abonnement';
  @override
  String get profileGoalsSection => 'Objectifs & Mesures';
  @override
  String get profileMainGoal => 'Objectif principal';
  @override
  String get profileCaloriesDay => 'Calories / jour';
  @override
  String get profileMacroTargets => 'Macros cibles';
  @override
  String get profileAccountSection => 'Compte';
  @override
  String get profileDataSection => 'Données';
  @override
  String get profileDeleteData => 'Supprimer mes données';
  @override
  String get profileDeleteIrreversible => 'Irréversible';
  @override
  String get profileDeleteConfirmTitle => 'Supprimer mes données ?';
  @override
  String get profileDeleteConfirmText => '⚠️ Cette action est irréversible. Tous vos repas, objectifs et données seront définitivement supprimés.';
  @override
  String get profileLogoutTitle => 'Se déconnecter ?';
  @override
  String get profileLogoutText => 'Vous serez redirigé vers l\'écran d\'accueil. Vos données sont sauvegardées.';
  @override
  String get profileLogoutButton => 'Déconnecter';
  @override
  String get profileLoginButton => 'Se connecter / S\'inscrire';
  @override
  String get profileLoginSubtitle => 'Sauvegardez vos données';
  @override
  String get profileModeSatiety => '🌿 Mode Satiété';
  @override
  String get profileModePerformance => '🔥 Mode Performance';
  @override
  String get profileGoalLoseWeight => 'Perte de poids 🌿';
  @override
  String get profileGoalGainMuscle => 'Prise de masse 💪';
  @override
  String get profileGoalMaintain => 'Maintien ⚖️';
  @override
  String get profileGoalEditTitle => 'Objectif principal';
  @override
  String get profileGoalLoseWeightOption => 'Perte de poids';
  @override
  String get profileGoalLoseWeightSub => 'Déficit calorique · mode Satiété';
  @override
  String get profileGoalGainMuscleOption => 'Prise de masse';
  @override
  String get profileGoalGainMuscleSub => 'Surplus calorique · mode Performance';
  @override
  String get profileGoalMaintainOption => 'Maintien';
  @override
  String get profileGoalMaintainSub => 'Équilibre calorique';
  @override
  String get profileDefaultUser => 'Utilisateur KALI';
  @override
  String get profileUpgradePlus => 'Passer à KALI+';
  @override
  String get profileUpgradeSubtitle => '7 jours gratuits · Fonctionnalités illimitées';
  @override
  String get profileVersion => 'KALI v1.0.0 · Made with ❤️';
  @override
  String get profileFeatureInDev => 'Fonctionnalité en cours de développement.';
  @override
  String get logTitle => 'Journal';
  @override
  String get logToday => 'Aujourd\'hui';
  @override
  String get logYesterday => 'Hier';
  @override
  String get logRemainingLabel => 'restant';
  @override
  String get logAddButton => 'Ajouter';
  @override
  String logNoMealForSlot(String slot) => 'Aucun repas pour $slot';
  @override
  String get logAddFoodPrompt => 'Tapez + pour ajouter un aliment';
  @override
  String get logDeleteTitle => 'Supprimer';
  @override
  String logDeleteMessage(String name) => 'Supprimer "$name" ?';
  @override
  String get logRecents => 'Récents';
  @override
  String get dialogCancel => 'Annuler';
  @override
  String get dialogSave => 'Valider';
  @override
  String get dialogDelete => 'Supprimer';
  @override
  String dialogEditTitle(String field) => 'Modifier : $field';
  @override
  String get dialogNewValue => 'Nouvelle valeur';
  @override
  String dialogNewField(String field) => 'Nouveau $field';
  @override
  String get authWelcomeBack => '👋 Bon retour !';
  @override
  String get authCreateAccount => '✨ Créer un compte';
  @override
  String get authEmail => 'Email';
  @override
  String get authPassword => 'Mot de passe';
  @override
  String get authLoginButton => 'Se connecter';
  @override
  String get authSignupButton => 'S\'inscrire';
  @override
  String get authNoAccount => 'Pas de compte ? S\'inscrire';
  @override
  String get authHasAccount => 'Déjà un compte ? Se connecter';
  @override
  String get authError => 'Identifiants incorrects. Réessayez.';
  @override
  String get weeklyBankingTitle => 'Weekly Banking';
  @override
  String get weeklyBankingDailyTarget => 'Objectif/j';
  @override
  String get weeklyBankingWeeklyTarget => 'Objectif semaine';
  @override
  String get weeklyBankingRemaining => 'Restant';
  @override
  String get weeklyBankingConsumed => 'Consommé';
  @override
  String get weeklyBankingDayDetails => 'Détails du jour';
  @override
  String errorGeneric(String message) => 'Erreur : $message';
  @override
  String get errorNetwork => 'Erreur réseau';
  @override
  String get errorNotConnected => 'Non connecté';
}
