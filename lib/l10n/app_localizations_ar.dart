// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navStatistic => 'الإحصائيات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get bannerTagline => 'خبراء الحاسوب المحمول';

  @override
  String get restartNotice => 'يجب إعادة تشغيل التطبيق';

  @override
  String get databaseTitle => 'قاعدة البيانات';

  @override
  String get databaseFileLabel => 'ملف قاعدة البيانات :';

  @override
  String get selectDatabase => 'اختيار قاعدة البيانات';

  @override
  String get restoreDatabaseLabel => 'استعادة قاعدة البيانات :';

  @override
  String get selectDatabaseFile => 'اختيار ملف قاعدة البيانات';

  @override
  String get emptyDatabaseFile => 'ملف قاعدة البيانات فارغ';

  @override
  String get createDatabaseName => 'سنة قاعدة البيانات الجديدة';

  @override
  String get createDatabase => 'إنشاء قاعدة بيانات جديدة';

  @override
  String get invalidDatabaseYear => 'أدخل سنة من 4 أرقام';

  @override
  String get databaseAlreadyExists => 'قاعدة البيانات موجودة بالفعل';

  @override
  String get databaseCreated => 'تم إنشاء قاعدة البيانات';

  @override
  String get monthlyChargeTitle => 'الرسوم الشهرية';

  @override
  String get chargeAmount => 'مبلغ الرسوم';

  @override
  String get mustBeNumber => 'يجب إدخال أرقام فقط!';

  @override
  String get filterHard => 'صعب';

  @override
  String get filterMedium => 'متوسط';

  @override
  String get filterNormal => 'عادي';

  @override
  String get searchHint => 'بحث';

  @override
  String get workStateTitle => 'حالة العمل';

  @override
  String get noDataShort => 'لا توجد بيانات';

  @override
  String get levelNormal => 'عادي';

  @override
  String get levelMedium => 'متوسط';

  @override
  String get levelHard => 'صعب';

  @override
  String get incompleteInfo => 'معلومات العنصر غير مكتملة';

  @override
  String get ok => 'موافق';

  @override
  String get cancelEditing => 'إلغاء التعديل';

  @override
  String get receiveNumber => 'رقم الاستلام';

  @override
  String get itemName => 'اسم العنصر';

  @override
  String get serialNumber => 'الرقم التسلسلي';

  @override
  String get price => 'السعر';

  @override
  String get remark => 'ملاحظة';

  @override
  String get maintenanceLevel => 'مستوى الصيانة :';

  @override
  String get editItem => 'تعديل العنصر';

  @override
  String get addItem => 'إضافة عنصر';

  @override
  String get confirmDeleteItem => 'تأكيد حذف هذا العنصر';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get serialLabel => 'الرقم التسلسلي :';

  @override
  String get remarkLabel => 'ملاحظات :';

  @override
  String get itemPictures => 'صور العنصر';

  @override
  String get editThisItem => 'تعديل هذا العنصر';

  @override
  String get deleteThisItem => 'حذف هذا العنصر';

  @override
  String get noItemYet => 'لا توجد عناصر بعد!';

  @override
  String receiveNumberInfo(String number) {
    return 'رقم الاستلام $number';
  }

  @override
  String priceWithCurrency(String amount, String currency) {
    return '$amount $currency';
  }

  @override
  String get currencySuffix => 'د.ج';

  @override
  String get closePictures => 'إغلاق الصور';

  @override
  String get previousPicture => 'الصورة السابقة';

  @override
  String get nextPicture => 'الصورة التالية';

  @override
  String get tabOverview => 'نظرة عامة';

  @override
  String get tabAccounting => 'المحاسبة';

  @override
  String get refreshStatistics => 'تحديث الإحصائيات';

  @override
  String totalOfYear(String year) {
    return 'الإجمالي لسنة $year';
  }

  @override
  String get totalInDatabase => 'الإجمالي في قاعدة البيانات';

  @override
  String get allYears => 'كل السنوات';

  @override
  String get kpiRevenue => 'الإيرادات';

  @override
  String get kpiExtraIncome => 'إيرادات إضافية';

  @override
  String get kpiExpenses => 'المصروفات';

  @override
  String get kpiFixedCharge => 'الرسوم الثابتة';

  @override
  String get kpiNet => 'الصافي';

  @override
  String get tooltipRevenue => 'إيرادات الإصلاحات للفترة المحددة';

  @override
  String get tooltipExtraIncome => 'إيرادات مضافة في المحاسبة';

  @override
  String get tooltipExpenses => 'مصروفات مضافة في المحاسبة';

  @override
  String get tooltipFixedCharge => 'رسوم شهرية ثابتة تُطبق على الأشهر النشطة';

  @override
  String get tooltipNet =>
      'الإيرادات + إيرادات إضافية - المصروفات - الرسوم الثابتة';

  @override
  String get settingsAction => 'الإعدادات';

  @override
  String accountingWithPeriod(String period) {
    return 'المحاسبة — $period';
  }

  @override
  String get addEntry => 'إضافة إدخال';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get netProfit => 'الربح الصافي';

  @override
  String get netFormula =>
      'الإيرادات + إيرادات إضافية - المصروفات - الرسوم الثابتة';

  @override
  String updatedAt(String time) {
    return 'آخر تحديث $time';
  }

  @override
  String get monthlyProfit => 'الربح الشهري';

  @override
  String get noMonthlyAccountingData => 'لا توجد بيانات محاسبية شهرية';

  @override
  String get incomeMinusExpenses => 'الإيرادات - المصروفات';

  @override
  String get charge => 'الرسوم';

  @override
  String get fixedChargeTooltip => 'الرسوم الثابتة لهذا الشهر النشط';

  @override
  String get dailyProfit => 'الربح اليومي';

  @override
  String get weeklyProfit => 'الربح الأسبوعي';

  @override
  String get monthlyProfitPeriod => 'شهري';

  @override
  String get yearlyProfit => 'الربح السنوي';

  @override
  String get noDailyProfitData => 'لا توجد بيانات للربح اليومي';

  @override
  String get noWeeklyProfitData => 'لا توجد بيانات للربح الأسبوعي';

  @override
  String get noYearlyProfitData => 'لا توجد بيانات للربح السنوي';

  @override
  String get periodDaily => 'يومي';

  @override
  String get periodWeekly => 'أسبوعي';

  @override
  String get periodYearly => 'سنوي';

  @override
  String get profitBeforeCharge => 'قبل الرسوم الشهرية الثابتة';

  @override
  String weekNumber(int week) {
    return 'الأسبوع $week';
  }

  @override
  String get accountingEntries => 'الإدخالات المحاسبية';

  @override
  String get filterAllTypes => 'كل الأنواع';

  @override
  String get filterExpense => 'مصروف';

  @override
  String get filterIncome => 'إيراد';

  @override
  String get filterAllMonths => 'كل الأشهر';

  @override
  String get sortOldestFirst => 'من الأقدم إلى الأحدث';

  @override
  String get sortNewestFirst => 'من الأحدث إلى الأقدم';

  @override
  String get groupShowFlat => 'عرض كقائمة مسطحة';

  @override
  String get groupByDay => 'تجميع حسب اليوم';

  @override
  String get clearFilters => 'مسح عوامل التصفية';

  @override
  String get fromDate => 'من تاريخ';

  @override
  String get toDate => 'إلى تاريخ';

  @override
  String get clearDateRange => 'مسح نطاق التاريخ';

  @override
  String get searchEntries => 'البحث في الإدخالات';

  @override
  String get noEntriesMatchFilter => 'لا توجد إدخالات تطابق عامل التصفية';

  @override
  String get noAccountingEntries => 'لا توجد إدخالات محاسبية';

  @override
  String get editEntry => 'تعديل هذا الإدخال';

  @override
  String get deleteEntry => 'حذف هذا الإدخال';

  @override
  String get deleteAccountingEntryTitle => 'حذف إدخال محاسبي';

  @override
  String deleteEntryConfirm(String category) {
    return 'حذف $category؟';
  }

  @override
  String get unknownCategory => 'فئة غير معروفة';

  @override
  String get unknownDay => 'يوم غير معروف';

  @override
  String get unknownMonth => 'شهر غير معروف';

  @override
  String get unknown => 'غير معروف';

  @override
  String entriesCount(int count, String total) {
    return '$count إدخال • $total';
  }

  @override
  String get editAccountingEntry => 'تعديل إدخال محاسبي';

  @override
  String get addAccountingEntry => 'إضافة إدخال محاسبي';

  @override
  String get day => 'اليوم';

  @override
  String get dayHint => 'yyyy-MM-dd';

  @override
  String get category => 'الفئة';

  @override
  String get description => 'الوصف';

  @override
  String get amount => 'المبلغ';

  @override
  String get categoryRequired => 'الفئة مطلوبة';

  @override
  String get amountPositive => 'أدخل مبلغًا أكبر من صفر';

  @override
  String get useDateFormat => 'استخدم yyyy-MM-dd';

  @override
  String get useValidDate => 'استخدم تاريخًا صالحًا';

  @override
  String get save => 'حفظ';

  @override
  String get dailyAmount => 'المبلغ اليومي';

  @override
  String get noDailyData => 'لا توجد بيانات يومية';

  @override
  String get noItemsForThisDay => 'لا توجد عناصر لهذا اليوم';

  @override
  String get unknownItem => 'عنصر غير معروف';

  @override
  String get monthlyStatistics => 'الإحصائيات الشهرية';

  @override
  String get noMonthlyData => 'لا توجد بيانات شهرية';

  @override
  String get items => 'العناصر';

  @override
  String get totalAmount => 'المبلغ الإجمالي';

  @override
  String get afterCharge => 'بعد الرسوم';
}
