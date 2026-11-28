// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navStatistic => 'Statistic';

  @override
  String get settingsLanguage => 'LANGUAGE';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get bannerTagline => 'LAPTOP SPECIALISTS';

  @override
  String get restartNotice => 'You need to restart the application';

  @override
  String get databaseTitle => 'DATABASE';

  @override
  String get databaseFileLabel => 'Database file :';

  @override
  String get selectDatabase => 'Select database';

  @override
  String get restoreDatabaseLabel => 'Restore database :';

  @override
  String get selectDatabaseFile => 'Select database file';

  @override
  String get emptyDatabaseFile => 'Empty database file';

  @override
  String get createDatabaseName => 'New database year';

  @override
  String get createDatabase => 'Create new database';

  @override
  String get invalidDatabaseYear => 'Enter a 4-digit year';

  @override
  String get databaseAlreadyExists => 'Database already exists';

  @override
  String get databaseCreated => 'Database created';

  @override
  String get monthlyChargeTitle => 'MONTHLY CHARGE';

  @override
  String get chargeAmount => 'Charge amount';

  @override
  String get mustBeNumber => 'Must be number only!';

  @override
  String get filterHard => 'HARD';

  @override
  String get filterMedium => 'MEDIUM';

  @override
  String get filterNormal => 'NORMAL';

  @override
  String get searchHint => 'SEARCH';

  @override
  String get workStateTitle => 'WORK STATE';

  @override
  String get noDataShort => 'No Data';

  @override
  String get levelNormal => 'Normal';

  @override
  String get levelMedium => 'Medium';

  @override
  String get levelHard => 'Hard';

  @override
  String get incompleteInfo => 'Incomplete item information';

  @override
  String get ok => 'OK';

  @override
  String get cancelEditing => 'Cancel editing';

  @override
  String get receiveNumber => 'Receive Number';

  @override
  String get itemName => 'Item name';

  @override
  String get serialNumber => 'Serial number';

  @override
  String get price => 'Price';

  @override
  String get remark => 'Remark';

  @override
  String get maintenanceLevel => 'Maintenance level :';

  @override
  String get editItem => 'Edit item';

  @override
  String get addItem => 'Add item';

  @override
  String get confirmDeleteItem => 'Confirm to delete this item';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get serialLabel => 'Serial:';

  @override
  String get remarkLabel => 'REMARK:';

  @override
  String get itemPictures => 'Item pictures';

  @override
  String get editThisItem => 'Edit this item';

  @override
  String get deleteThisItem => 'Delete this item';

  @override
  String get noItemYet => 'NO ITEM YET!';

  @override
  String receiveNumberInfo(String number) {
    return 'R/N° $number';
  }

  @override
  String priceWithCurrency(String amount, String currency) {
    return '$amount $currency';
  }

  @override
  String get currencySuffix => 'DZA';

  @override
  String get closePictures => 'Close pictures';

  @override
  String get previousPicture => 'Previous picture';

  @override
  String get nextPicture => 'Next picture';

  @override
  String get tabOverview => 'OVERVIEW';

  @override
  String get tabAccounting => 'ACCOUNTING';

  @override
  String get refreshStatistics => 'Refresh statistics';

  @override
  String totalOfYear(String year) {
    return 'TOTAL OF $year';
  }

  @override
  String get totalInDatabase => 'TOTAL IN DATABASE';

  @override
  String get allYears => 'ALL YEARS';

  @override
  String get kpiRevenue => 'REVENUE';

  @override
  String get kpiExtraIncome => 'EXTRA INCOME';

  @override
  String get kpiExpenses => 'EXPENSES';

  @override
  String get kpiFixedCharge => 'FIXED CHARGE';

  @override
  String get kpiNet => 'NET';

  @override
  String get tooltipRevenue => 'Repair revenue for the active period';

  @override
  String get tooltipExtraIncome => 'Income entries added in accounting';

  @override
  String get tooltipExpenses => 'Expense entries added in accounting';

  @override
  String get tooltipFixedCharge =>
      'Monthly fixed charge applied to months with activity';

  @override
  String get tooltipNet => 'Revenue + extra income - expenses - fixed charge';

  @override
  String get settingsAction => 'SETTINGS';

  @override
  String accountingWithPeriod(String period) {
    return 'ACCOUNTING — $period';
  }

  @override
  String get addEntry => 'ADD ENTRY';

  @override
  String get retry => 'RETRY';

  @override
  String get netProfit => 'NET PROFIT';

  @override
  String get netFormula => 'Revenue + extra income - expenses - fixed charge';

  @override
  String updatedAt(String time) {
    return 'UPDATED $time';
  }

  @override
  String get monthlyProfit => 'MONTHLY PROFIT';

  @override
  String get noMonthlyAccountingData => 'NO MONTHLY ACCOUNTING DATA YET!';

  @override
  String get incomeMinusExpenses => 'Income - Expenses';

  @override
  String get charge => 'Charge';

  @override
  String get fixedChargeTooltip => 'Fixed charge for this active month';

  @override
  String get dailyProfit => 'DAILY PROFIT';

  @override
  String get weeklyProfit => 'WEEKLY PROFIT';

  @override
  String get monthlyProfitPeriod => 'MONTHLY';

  @override
  String get yearlyProfit => 'YEARLY PROFIT';

  @override
  String get noDailyProfitData => 'NO DAILY PROFIT DATA YET!';

  @override
  String get noWeeklyProfitData => 'NO WEEKLY PROFIT DATA YET!';

  @override
  String get noYearlyProfitData => 'NO YEARLY PROFIT DATA YET!';

  @override
  String get periodDaily => 'DAILY';

  @override
  String get periodWeekly => 'WEEKLY';

  @override
  String get periodYearly => 'YEARLY';

  @override
  String get profitBeforeCharge => 'Before fixed monthly charge';

  @override
  String weekNumber(int week) {
    return 'WEEK $week';
  }

  @override
  String get accountingEntries => 'ACCOUNTING ENTRIES';

  @override
  String get filterAllTypes => 'ALL TYPES';

  @override
  String get filterExpense => 'EXPENSE';

  @override
  String get filterIncome => 'INCOME';

  @override
  String get filterAllMonths => 'ALL MONTHS';

  @override
  String get sortOldestFirst => 'Oldest first';

  @override
  String get sortNewestFirst => 'Newest first';

  @override
  String get groupShowFlat => 'Show flat list';

  @override
  String get groupByDay => 'Group by day';

  @override
  String get clearFilters => 'CLEAR FILTERS';

  @override
  String get fromDate => 'FROM DATE';

  @override
  String get toDate => 'TO DATE';

  @override
  String get clearDateRange => 'Clear date range';

  @override
  String get searchEntries => 'Search entries';

  @override
  String get noEntriesMatchFilter => 'NO ENTRIES MATCH THIS FILTER';

  @override
  String get noAccountingEntries => 'NO ACCOUNTING ENTRIES YET';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get deleteEntry => 'Delete entry';

  @override
  String get deleteAccountingEntryTitle => 'DELETE ACCOUNTING ENTRY';

  @override
  String deleteEntryConfirm(String category) {
    return 'Delete $category?';
  }

  @override
  String get unknownCategory => 'Unknown category';

  @override
  String get unknownDay => 'Unknown day';

  @override
  String get unknownMonth => 'Unknown month';

  @override
  String get unknown => 'Unknown';

  @override
  String entriesCount(int count, String total) {
    return '$count entries • $total';
  }

  @override
  String get editAccountingEntry => 'EDIT ACCOUNTING ENTRY';

  @override
  String get addAccountingEntry => 'ADD ACCOUNTING ENTRY';

  @override
  String get day => 'Day';

  @override
  String get dayHint => 'yyyy-MM-dd';

  @override
  String get category => 'Category';

  @override
  String get description => 'Description';

  @override
  String get amount => 'Amount';

  @override
  String get categoryRequired => 'Category is required';

  @override
  String get amountPositive => 'Enter an amount greater than zero';

  @override
  String get useDateFormat => 'Use yyyy-MM-dd';

  @override
  String get useValidDate => 'Use a valid date';

  @override
  String get save => 'SAVE';

  @override
  String get dailyAmount => 'DAILY AMOUNT';

  @override
  String get noDailyData => 'NO DAILY DATA YET!';

  @override
  String get noItemsForThisDay => 'NO ITEMS FOR THIS DAY';

  @override
  String get unknownItem => 'Unknown item';

  @override
  String get monthlyStatistics => 'MONTHLY STATISTICS';

  @override
  String get noMonthlyData => 'NO MONTHLY DATA YET!';

  @override
  String get items => 'ITEMS';

  @override
  String get totalAmount => 'TOTAL AMOUNT';

  @override
  String get afterCharge => 'AFTER CHARGE';
}
