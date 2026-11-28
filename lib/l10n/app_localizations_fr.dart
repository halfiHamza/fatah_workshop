// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navHome => 'Accueil';

  @override
  String get navStatistic => 'Statistiques';

  @override
  String get settingsLanguage => 'LANGUE';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get bannerTagline => 'LES SPÉCIALISTES DU PC PORTABLE';

  @override
  String get restartNotice => 'Vous devez redémarrer l\'application';

  @override
  String get databaseTitle => 'BASE DE DONNÉES';

  @override
  String get databaseFileLabel => 'Fichier de base de données :';

  @override
  String get selectDatabase => 'Sélectionner la base de données';

  @override
  String get restoreDatabaseLabel => 'Restaurer la base de données :';

  @override
  String get selectDatabaseFile => 'Sélectionner un fichier de base de données';

  @override
  String get emptyDatabaseFile => 'Fichier de base de données vide';

  @override
  String get createDatabaseName => 'Année de la nouvelle base';

  @override
  String get createDatabase => 'Créer une nouvelle base de données';

  @override
  String get invalidDatabaseYear => 'Saisissez une année à 4 chiffres';

  @override
  String get databaseAlreadyExists => 'La base de données existe déjà';

  @override
  String get databaseCreated => 'Base de données créée';

  @override
  String get monthlyChargeTitle => 'CHARGE MENSUELLE';

  @override
  String get chargeAmount => 'Montant de la charge';

  @override
  String get mustBeNumber => 'Doit contenir uniquement des chiffres !';

  @override
  String get filterHard => 'DIFFICILE';

  @override
  String get filterMedium => 'MOYEN';

  @override
  String get filterNormal => 'NORMAL';

  @override
  String get searchHint => 'RECHERCHER';

  @override
  String get workStateTitle => 'ÉTAT DU TRAVAIL';

  @override
  String get noDataShort => 'Aucune donnée';

  @override
  String get levelNormal => 'Normal';

  @override
  String get levelMedium => 'Moyen';

  @override
  String get levelHard => 'Difficile';

  @override
  String get incompleteInfo => 'Informations de l\'article incomplètes';

  @override
  String get ok => 'OK';

  @override
  String get cancelEditing => 'Annuler la modification';

  @override
  String get receiveNumber => 'Numéro de réception';

  @override
  String get itemName => 'Nom de l\'article';

  @override
  String get serialNumber => 'Numéro de série';

  @override
  String get price => 'Prix';

  @override
  String get remark => 'Remarque';

  @override
  String get maintenanceLevel => 'Niveau de maintenance :';

  @override
  String get editItem => 'Modifier l\'article';

  @override
  String get addItem => 'Ajouter l\'article';

  @override
  String get confirmDeleteItem => 'Confirmer la suppression de cet article';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get serialLabel => 'Série :';

  @override
  String get remarkLabel => 'REMARQUE :';

  @override
  String get itemPictures => 'Photos de l\'article';

  @override
  String get editThisItem => 'Modifier cet article';

  @override
  String get deleteThisItem => 'Supprimer cet article';

  @override
  String get noItemYet => 'AUCUN ARTICLE !';

  @override
  String receiveNumberInfo(String number) {
    return 'N° de réception $number';
  }

  @override
  String priceWithCurrency(String amount, String currency) {
    return '$amount $currency';
  }

  @override
  String get currencySuffix => 'DZA';

  @override
  String get closePictures => 'Fermer les photos';

  @override
  String get previousPicture => 'Photo précédente';

  @override
  String get nextPicture => 'Photo suivante';

  @override
  String get tabOverview => 'APERÇU';

  @override
  String get tabAccounting => 'COMPTABILITÉ';

  @override
  String get refreshStatistics => 'Actualiser les statistiques';

  @override
  String totalOfYear(String year) {
    return 'TOTAL DE $year';
  }

  @override
  String get totalInDatabase => 'TOTAL DANS LA BASE DE DONNÉES';

  @override
  String get allYears => 'TOUTES LES ANNÉES';

  @override
  String get kpiRevenue => 'REVENUS';

  @override
  String get kpiExtraIncome => 'REVENU SUPPLÉMENTAIRE';

  @override
  String get kpiExpenses => 'DÉPENSES';

  @override
  String get kpiFixedCharge => 'CHARGE FIXE';

  @override
  String get kpiNet => 'NET';

  @override
  String get tooltipRevenue => 'Revenus des réparations pour la période active';

  @override
  String get tooltipExtraIncome =>
      'Entrées de revenus ajoutées en comptabilité';

  @override
  String get tooltipExpenses => 'Dépenses ajoutées en comptabilité';

  @override
  String get tooltipFixedCharge =>
      'Charge mensuelle fixe appliquée aux mois actifs';

  @override
  String get tooltipNet =>
      'Revenus + revenus supplémentaires - dépenses - charge fixe';

  @override
  String get settingsAction => 'PARAMÈTRES';

  @override
  String accountingWithPeriod(String period) {
    return 'COMPTABILITÉ — $period';
  }

  @override
  String get addEntry => 'AJOUTER UNE ENTRÉE';

  @override
  String get retry => 'RÉESSAYER';

  @override
  String get netProfit => 'BÉNÉFICE NET';

  @override
  String get netFormula =>
      'Revenus + revenus supplémentaires - dépenses - charge fixe';

  @override
  String updatedAt(String time) {
    return 'MIS À JOUR $time';
  }

  @override
  String get monthlyProfit => 'PROFIT MENSUEL';

  @override
  String get noMonthlyAccountingData => 'AUCUNE DONNÉE COMPTABLE MENSUELLE';

  @override
  String get incomeMinusExpenses => 'Revenus - Dépenses';

  @override
  String get charge => 'Charge';

  @override
  String get fixedChargeTooltip => 'Charge fixe pour ce mois actif';

  @override
  String get dailyProfit => 'BÉNÉFICE JOURNALIER';

  @override
  String get weeklyProfit => 'BÉNÉFICE HEBDOMADAIRE';

  @override
  String get monthlyProfitPeriod => 'MENSUEL';

  @override
  String get yearlyProfit => 'BÉNÉFICE ANNUEL';

  @override
  String get noDailyProfitData => 'AUCUNE DONNÉE DE BÉNÉFICE JOURNALIER';

  @override
  String get noWeeklyProfitData => 'AUCUNE DONNÉE DE BÉNÉFICE HEBDOMADAIRE';

  @override
  String get noYearlyProfitData => 'AUCUNE DONNÉE DE BÉNÉFICE ANNUEL';

  @override
  String get periodDaily => 'JOURNALIER';

  @override
  String get periodWeekly => 'HEBDOMADAIRE';

  @override
  String get periodYearly => 'ANNUEL';

  @override
  String get profitBeforeCharge => 'Avant charge fixe mensuelle';

  @override
  String weekNumber(int week) {
    return 'SEMAINE $week';
  }

  @override
  String get accountingEntries => 'ENTRÉES COMPTABLES';

  @override
  String get filterAllTypes => 'TOUS LES TYPES';

  @override
  String get filterExpense => 'DÉPENSE';

  @override
  String get filterIncome => 'REVENU';

  @override
  String get filterAllMonths => 'TOUS LES MOIS';

  @override
  String get sortOldestFirst => 'Du plus ancien au plus récent';

  @override
  String get sortNewestFirst => 'Du plus récent au plus ancien';

  @override
  String get groupShowFlat => 'Afficher en liste plate';

  @override
  String get groupByDay => 'Grouper par jour';

  @override
  String get clearFilters => 'EFFACER LES FILTRES';

  @override
  String get fromDate => 'DATE DE DÉBUT';

  @override
  String get toDate => 'DATE DE FIN';

  @override
  String get clearDateRange => 'Effacer la plage de dates';

  @override
  String get searchEntries => 'Rechercher des entrées';

  @override
  String get noEntriesMatchFilter => 'AUCUNE ENTRÉE NE CORRESPOND AU FILTRE';

  @override
  String get noAccountingEntries => 'AUCUNE ENTRÉE COMPTABLE';

  @override
  String get editEntry => 'Modifier cette entrée';

  @override
  String get deleteEntry => 'Supprimer cette entrée';

  @override
  String get deleteAccountingEntryTitle => 'SUPPRIMER ENTRÉE COMPTABLE';

  @override
  String deleteEntryConfirm(String category) {
    return 'Supprimer $category ?';
  }

  @override
  String get unknownCategory => 'Catégorie inconnue';

  @override
  String get unknownDay => 'Jour inconnu';

  @override
  String get unknownMonth => 'Mois inconnu';

  @override
  String get unknown => 'Inconnu';

  @override
  String entriesCount(int count, String total) {
    return '$count entrées • $total';
  }

  @override
  String get editAccountingEntry => 'MODIFIER ENTRÉE COMPTABLE';

  @override
  String get addAccountingEntry => 'AJOUTER UNE ENTRÉE COMPTABLE';

  @override
  String get day => 'Jour';

  @override
  String get dayHint => 'yyyy-MM-dd';

  @override
  String get category => 'Catégorie';

  @override
  String get description => 'Description';

  @override
  String get amount => 'Montant';

  @override
  String get categoryRequired => 'La catégorie est obligatoire';

  @override
  String get amountPositive => 'Saisir un montant supérieur à zéro';

  @override
  String get useDateFormat => 'Utiliser yyyy-MM-dd';

  @override
  String get useValidDate => 'Utiliser une date valide';

  @override
  String get save => 'ENREGISTRER';

  @override
  String get dailyAmount => 'MONTANT JOURNALIER';

  @override
  String get noDailyData => 'AUCUNE DONNÉE JOURNALIÈRE';

  @override
  String get noItemsForThisDay => 'AUCUN ARTICLE POUR CE JOUR';

  @override
  String get unknownItem => 'Article inconnu';

  @override
  String get monthlyStatistics => 'STATISTIQUES MENSUELLES';

  @override
  String get noMonthlyData => 'AUCUNE DONNÉE MENSUELLE';

  @override
  String get items => 'ARTICLES';

  @override
  String get totalAmount => 'MONTANT TOTAL';

  @override
  String get afterCharge => 'APRÈS CHARGE';
}
