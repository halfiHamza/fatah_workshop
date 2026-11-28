import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navStatistic.
  ///
  /// In en, this message translates to:
  /// **'Statistic'**
  String get navStatistic;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE'**
  String get settingsLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @bannerTagline.
  ///
  /// In en, this message translates to:
  /// **'LAPTOP SPECIALISTS'**
  String get bannerTagline;

  /// No description provided for @restartNotice.
  ///
  /// In en, this message translates to:
  /// **'You need to restart the application'**
  String get restartNotice;

  /// No description provided for @databaseTitle.
  ///
  /// In en, this message translates to:
  /// **'DATABASE'**
  String get databaseTitle;

  /// No description provided for @databaseFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Database file :'**
  String get databaseFileLabel;

  /// No description provided for @selectDatabase.
  ///
  /// In en, this message translates to:
  /// **'Select database'**
  String get selectDatabase;

  /// No description provided for @restoreDatabaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Restore database :'**
  String get restoreDatabaseLabel;

  /// No description provided for @selectDatabaseFile.
  ///
  /// In en, this message translates to:
  /// **'Select database file'**
  String get selectDatabaseFile;

  /// No description provided for @emptyDatabaseFile.
  ///
  /// In en, this message translates to:
  /// **'Empty database file'**
  String get emptyDatabaseFile;

  /// No description provided for @createDatabaseName.
  ///
  /// In en, this message translates to:
  /// **'New database year'**
  String get createDatabaseName;

  /// No description provided for @createDatabase.
  ///
  /// In en, this message translates to:
  /// **'Create new database'**
  String get createDatabase;

  /// No description provided for @invalidDatabaseYear.
  ///
  /// In en, this message translates to:
  /// **'Enter a 4-digit year'**
  String get invalidDatabaseYear;

  /// No description provided for @databaseAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Database already exists'**
  String get databaseAlreadyExists;

  /// No description provided for @databaseCreated.
  ///
  /// In en, this message translates to:
  /// **'Database created'**
  String get databaseCreated;

  /// No description provided for @monthlyChargeTitle.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY CHARGE'**
  String get monthlyChargeTitle;

  /// No description provided for @chargeAmount.
  ///
  /// In en, this message translates to:
  /// **'Charge amount'**
  String get chargeAmount;

  /// No description provided for @mustBeNumber.
  ///
  /// In en, this message translates to:
  /// **'Must be number only!'**
  String get mustBeNumber;

  /// No description provided for @filterHard.
  ///
  /// In en, this message translates to:
  /// **'HARD'**
  String get filterHard;

  /// No description provided for @filterMedium.
  ///
  /// In en, this message translates to:
  /// **'MEDIUM'**
  String get filterMedium;

  /// No description provided for @filterNormal.
  ///
  /// In en, this message translates to:
  /// **'NORMAL'**
  String get filterNormal;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'SEARCH'**
  String get searchHint;

  /// No description provided for @workStateTitle.
  ///
  /// In en, this message translates to:
  /// **'WORK STATE'**
  String get workStateTitle;

  /// No description provided for @noDataShort.
  ///
  /// In en, this message translates to:
  /// **'No Data'**
  String get noDataShort;

  /// No description provided for @levelNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get levelNormal;

  /// No description provided for @levelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get levelMedium;

  /// No description provided for @levelHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get levelHard;

  /// No description provided for @incompleteInfo.
  ///
  /// In en, this message translates to:
  /// **'Incomplete item information'**
  String get incompleteInfo;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancelEditing.
  ///
  /// In en, this message translates to:
  /// **'Cancel editing'**
  String get cancelEditing;

  /// No description provided for @receiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Receive Number'**
  String get receiveNumber;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get itemName;

  /// No description provided for @serialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get serialNumber;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @remark.
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get remark;

  /// No description provided for @maintenanceLevel.
  ///
  /// In en, this message translates to:
  /// **'Maintenance level :'**
  String get maintenanceLevel;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItem;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @confirmDeleteItem.
  ///
  /// In en, this message translates to:
  /// **'Confirm to delete this item'**
  String get confirmDeleteItem;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @serialLabel.
  ///
  /// In en, this message translates to:
  /// **'Serial:'**
  String get serialLabel;

  /// No description provided for @remarkLabel.
  ///
  /// In en, this message translates to:
  /// **'REMARK:'**
  String get remarkLabel;

  /// No description provided for @itemPictures.
  ///
  /// In en, this message translates to:
  /// **'Item pictures'**
  String get itemPictures;

  /// No description provided for @editThisItem.
  ///
  /// In en, this message translates to:
  /// **'Edit this item'**
  String get editThisItem;

  /// No description provided for @deleteThisItem.
  ///
  /// In en, this message translates to:
  /// **'Delete this item'**
  String get deleteThisItem;

  /// No description provided for @noItemYet.
  ///
  /// In en, this message translates to:
  /// **'NO ITEM YET!'**
  String get noItemYet;

  /// No description provided for @receiveNumberInfo.
  ///
  /// In en, this message translates to:
  /// **'R/N° {number}'**
  String receiveNumberInfo(String number);

  /// No description provided for @priceWithCurrency.
  ///
  /// In en, this message translates to:
  /// **'{amount} {currency}'**
  String priceWithCurrency(String amount, String currency);

  /// No description provided for @currencySuffix.
  ///
  /// In en, this message translates to:
  /// **'DZA'**
  String get currencySuffix;

  /// No description provided for @closePictures.
  ///
  /// In en, this message translates to:
  /// **'Close pictures'**
  String get closePictures;

  /// No description provided for @previousPicture.
  ///
  /// In en, this message translates to:
  /// **'Previous picture'**
  String get previousPicture;

  /// No description provided for @nextPicture.
  ///
  /// In en, this message translates to:
  /// **'Next picture'**
  String get nextPicture;

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'OVERVIEW'**
  String get tabOverview;

  /// No description provided for @tabAccounting.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNTING'**
  String get tabAccounting;

  /// No description provided for @refreshStatistics.
  ///
  /// In en, this message translates to:
  /// **'Refresh statistics'**
  String get refreshStatistics;

  /// No description provided for @totalOfYear.
  ///
  /// In en, this message translates to:
  /// **'TOTAL OF {year}'**
  String totalOfYear(String year);

  /// No description provided for @totalInDatabase.
  ///
  /// In en, this message translates to:
  /// **'TOTAL IN DATABASE'**
  String get totalInDatabase;

  /// No description provided for @allYears.
  ///
  /// In en, this message translates to:
  /// **'ALL YEARS'**
  String get allYears;

  /// No description provided for @kpiRevenue.
  ///
  /// In en, this message translates to:
  /// **'REVENUE'**
  String get kpiRevenue;

  /// No description provided for @kpiExtraIncome.
  ///
  /// In en, this message translates to:
  /// **'EXTRA INCOME'**
  String get kpiExtraIncome;

  /// No description provided for @kpiExpenses.
  ///
  /// In en, this message translates to:
  /// **'EXPENSES'**
  String get kpiExpenses;

  /// No description provided for @kpiFixedCharge.
  ///
  /// In en, this message translates to:
  /// **'FIXED CHARGE'**
  String get kpiFixedCharge;

  /// No description provided for @kpiNet.
  ///
  /// In en, this message translates to:
  /// **'NET'**
  String get kpiNet;

  /// No description provided for @tooltipRevenue.
  ///
  /// In en, this message translates to:
  /// **'Repair revenue for the active period'**
  String get tooltipRevenue;

  /// No description provided for @tooltipExtraIncome.
  ///
  /// In en, this message translates to:
  /// **'Income entries added in accounting'**
  String get tooltipExtraIncome;

  /// No description provided for @tooltipExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expense entries added in accounting'**
  String get tooltipExpenses;

  /// No description provided for @tooltipFixedCharge.
  ///
  /// In en, this message translates to:
  /// **'Monthly fixed charge applied to months with activity'**
  String get tooltipFixedCharge;

  /// No description provided for @tooltipNet.
  ///
  /// In en, this message translates to:
  /// **'Revenue + extra income - expenses - fixed charge'**
  String get tooltipNet;

  /// No description provided for @settingsAction.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get settingsAction;

  /// No description provided for @accountingWithPeriod.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNTING — {period}'**
  String accountingWithPeriod(String period);

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'ADD ENTRY'**
  String get addEntry;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'RETRY'**
  String get retry;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'NET PROFIT'**
  String get netProfit;

  /// No description provided for @netFormula.
  ///
  /// In en, this message translates to:
  /// **'Revenue + extra income - expenses - fixed charge'**
  String get netFormula;

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'UPDATED {time}'**
  String updatedAt(String time);

  /// No description provided for @monthlyProfit.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY PROFIT'**
  String get monthlyProfit;

  /// No description provided for @noMonthlyAccountingData.
  ///
  /// In en, this message translates to:
  /// **'NO MONTHLY ACCOUNTING DATA YET!'**
  String get noMonthlyAccountingData;

  /// No description provided for @incomeMinusExpenses.
  ///
  /// In en, this message translates to:
  /// **'Income - Expenses'**
  String get incomeMinusExpenses;

  /// No description provided for @charge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get charge;

  /// No description provided for @fixedChargeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Fixed charge for this active month'**
  String get fixedChargeTooltip;

  /// No description provided for @dailyProfit.
  ///
  /// In en, this message translates to:
  /// **'DAILY PROFIT'**
  String get dailyProfit;

  /// No description provided for @weeklyProfit.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY PROFIT'**
  String get weeklyProfit;

  /// No description provided for @monthlyProfitPeriod.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY'**
  String get monthlyProfitPeriod;

  /// No description provided for @yearlyProfit.
  ///
  /// In en, this message translates to:
  /// **'YEARLY PROFIT'**
  String get yearlyProfit;

  /// No description provided for @noDailyProfitData.
  ///
  /// In en, this message translates to:
  /// **'NO DAILY PROFIT DATA YET!'**
  String get noDailyProfitData;

  /// No description provided for @noWeeklyProfitData.
  ///
  /// In en, this message translates to:
  /// **'NO WEEKLY PROFIT DATA YET!'**
  String get noWeeklyProfitData;

  /// No description provided for @noYearlyProfitData.
  ///
  /// In en, this message translates to:
  /// **'NO YEARLY PROFIT DATA YET!'**
  String get noYearlyProfitData;

  /// No description provided for @periodDaily.
  ///
  /// In en, this message translates to:
  /// **'DAILY'**
  String get periodDaily;

  /// No description provided for @periodWeekly.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY'**
  String get periodWeekly;

  /// No description provided for @periodYearly.
  ///
  /// In en, this message translates to:
  /// **'YEARLY'**
  String get periodYearly;

  /// No description provided for @profitBeforeCharge.
  ///
  /// In en, this message translates to:
  /// **'Before fixed monthly charge'**
  String get profitBeforeCharge;

  /// No description provided for @weekNumber.
  ///
  /// In en, this message translates to:
  /// **'WEEK {week}'**
  String weekNumber(int week);

  /// No description provided for @accountingEntries.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNTING ENTRIES'**
  String get accountingEntries;

  /// No description provided for @filterAllTypes.
  ///
  /// In en, this message translates to:
  /// **'ALL TYPES'**
  String get filterAllTypes;

  /// No description provided for @filterExpense.
  ///
  /// In en, this message translates to:
  /// **'EXPENSE'**
  String get filterExpense;

  /// No description provided for @filterIncome.
  ///
  /// In en, this message translates to:
  /// **'INCOME'**
  String get filterIncome;

  /// No description provided for @filterAllMonths.
  ///
  /// In en, this message translates to:
  /// **'ALL MONTHS'**
  String get filterAllMonths;

  /// No description provided for @sortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldestFirst;

  /// No description provided for @sortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewestFirst;

  /// No description provided for @groupShowFlat.
  ///
  /// In en, this message translates to:
  /// **'Show flat list'**
  String get groupShowFlat;

  /// No description provided for @groupByDay.
  ///
  /// In en, this message translates to:
  /// **'Group by day'**
  String get groupByDay;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'CLEAR FILTERS'**
  String get clearFilters;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'FROM DATE'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In en, this message translates to:
  /// **'TO DATE'**
  String get toDate;

  /// No description provided for @clearDateRange.
  ///
  /// In en, this message translates to:
  /// **'Clear date range'**
  String get clearDateRange;

  /// No description provided for @searchEntries.
  ///
  /// In en, this message translates to:
  /// **'Search entries'**
  String get searchEntries;

  /// No description provided for @noEntriesMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'NO ENTRIES MATCH THIS FILTER'**
  String get noEntriesMatchFilter;

  /// No description provided for @noAccountingEntries.
  ///
  /// In en, this message translates to:
  /// **'NO ACCOUNTING ENTRIES YET'**
  String get noAccountingEntries;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntry;

  /// No description provided for @deleteAccountingEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'DELETE ACCOUNTING ENTRY'**
  String get deleteAccountingEntryTitle;

  /// No description provided for @deleteEntryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {category}?'**
  String deleteEntryConfirm(String category);

  /// No description provided for @unknownCategory.
  ///
  /// In en, this message translates to:
  /// **'Unknown category'**
  String get unknownCategory;

  /// No description provided for @unknownDay.
  ///
  /// In en, this message translates to:
  /// **'Unknown day'**
  String get unknownDay;

  /// No description provided for @unknownMonth.
  ///
  /// In en, this message translates to:
  /// **'Unknown month'**
  String get unknownMonth;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @entriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} entries • {total}'**
  String entriesCount(int count, String total);

  /// No description provided for @editAccountingEntry.
  ///
  /// In en, this message translates to:
  /// **'EDIT ACCOUNTING ENTRY'**
  String get editAccountingEntry;

  /// No description provided for @addAccountingEntry.
  ///
  /// In en, this message translates to:
  /// **'ADD ACCOUNTING ENTRY'**
  String get addAccountingEntry;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @dayHint.
  ///
  /// In en, this message translates to:
  /// **'yyyy-MM-dd'**
  String get dayHint;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @categoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Category is required'**
  String get categoryRequired;

  /// No description provided for @amountPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero'**
  String get amountPositive;

  /// No description provided for @useDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Use yyyy-MM-dd'**
  String get useDateFormat;

  /// No description provided for @useValidDate.
  ///
  /// In en, this message translates to:
  /// **'Use a valid date'**
  String get useValidDate;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'SAVE'**
  String get save;

  /// No description provided for @dailyAmount.
  ///
  /// In en, this message translates to:
  /// **'DAILY AMOUNT'**
  String get dailyAmount;

  /// No description provided for @noDailyData.
  ///
  /// In en, this message translates to:
  /// **'NO DAILY DATA YET!'**
  String get noDailyData;

  /// No description provided for @noItemsForThisDay.
  ///
  /// In en, this message translates to:
  /// **'NO ITEMS FOR THIS DAY'**
  String get noItemsForThisDay;

  /// No description provided for @unknownItem.
  ///
  /// In en, this message translates to:
  /// **'Unknown item'**
  String get unknownItem;

  /// No description provided for @monthlyStatistics.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY STATISTICS'**
  String get monthlyStatistics;

  /// No description provided for @noMonthlyData.
  ///
  /// In en, this message translates to:
  /// **'NO MONTHLY DATA YET!'**
  String get noMonthlyData;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'ITEMS'**
  String get items;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'TOTAL AMOUNT'**
  String get totalAmount;

  /// No description provided for @afterCharge.
  ///
  /// In en, this message translates to:
  /// **'AFTER CHARGE'**
  String get afterCharge;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
