import '../models/expense.dart';
import '../models/harvest.dart';

class AppStrings {
  final bool isMarathi;
  AppStrings(String locale) : isMarathi = locale == 'mr';

  String _t(String en, String mr) => isMarathi ? mr : en;

  // Language toggle label shown in AppBar
  String get langToggle => isMarathi ? 'EN' : 'अ';

  // Navigation
  String get navCrops => _t('My Crops', 'माझी पिके');
  String get navExpenses => _t('Expenses', 'खर्च');
  String get navHarvest => _t('Harvest', 'कापणी');
  String get navAnalysis => _t('Analysis', 'विश्लेषण');
  String get navSettings => _t('Settings', 'सेटिंग्ज');

  // Settings screen
  String get settingsTitle => _t('Settings', 'सेटिंग्ज');
  String get settingsLanguage => _t('Language', 'भाषा');
  String get settingsLanguageEnglish => 'English';
  String get settingsLanguageMarathi => 'मराठी';

  // Common
  String get cancel => _t('Cancel', 'रद्द करा');
  String get delete => _t('Delete', 'हटवा');
  String get all => _t('All', 'सर्व');
  String get allCrops => _t('All Crops', 'सर्व पिके');
  String get crop => _t('Crop', 'पीक');
  String get date => _t('Date', 'तारीख');
  String get quantity => _t('Quantity', 'प्रमाण');
  String get unit => _t('Unit', 'एकक');
  String get category => _t('Category', 'श्रेणी');
  String get noStock => _t('No stock', 'साठा नाही');

  // Validation
  String get validRequired => _t('Required', 'आवश्यक आहे');
  String get validNumber => _t('Enter a valid number', 'योग्य संख्या टाका');
  String get validPositive => _t('Must be > 0', '0 पेक्षा जास्त हवे');
  String get validInvalid => _t('Invalid', 'चुकीचे');

  // Crops screen
  String get noCropsYet => _t('No crops yet', 'अजून पिके नाहीत');
  String get noCropsSub => _t(
    'Tap the button below to add your first crop season',
    'पहिले पीक जोडण्यासाठी खालील बटण दाबा',
  );
  String get addCrop => _t('Add Crop', 'पीक जोडा');
  String get addCropSeason => _t('Add Crop Season', 'पीक हंगाम जोडा');
  String get cropName => _t('Crop Name', 'पिकाचे नाव');
  String get cropNameHint => _t('e.g. Wheat, गहू', 'उदा. गहू, Wheat');
  String get season => _t('Season', 'हंगाम');
  String get landArea => _t('Land Area (acres)', 'जमीन क्षेत्र (एकर)');
  String get sowingDate => _t('Sowing Date', 'पेरणीची तारीख');
  String get deleteCropTitle => _t('Delete Crop?', 'पीक हटवायचे?');
  String deleteCropConfirm(String name) => _t(
    'This will delete "$name" and all its expenses & harvest data.',
    '"$name" आणि त्याचे सर्व खर्च व कापणी डेटा हटवले जातील.',
  );
  String get sown => _t('Sown', 'पेरणी');
  String get cost => _t('Cost', 'खर्च');
  String get stock => _t('Stock', 'साठा');
  String get perAcre => _t('/acre', '/एकर');
  String get net => _t('net', 'निव्वळ');
  String harvestCount(int n) =>
      _t('$n harvest${n > 1 ? 's' : ''}', '$n कापणी');

  // Expenses screen
  String get addCropFirstExpense =>
      _t('Add a crop first to track expenses', 'खर्च नोंदवण्यासाठी आधी पीक जोडा');
  String get totalSpent => _t('Total Spent', 'एकूण खर्च');
  String get biggestCost => _t('Biggest Cost', 'सर्वात मोठा खर्च');
  String get expenseBreakdown => _t('Expense Breakdown', 'खर्चाची माहिती');
  String get addExpense => _t('Add Expense', 'खर्च जोडा');
  String get editExpense => _t('Edit Expense', 'खर्च संपादित करा');
  String get amountRs => _t('Amount (₹)', 'रक्कम (₹)');
  String get descriptionOptional =>
      _t('Description (optional)', 'वर्णन (पर्यायी)');
  String get saveChanges => _t('Save Changes', 'बदल जतन करा');
  String get noExpensesFound =>
      _t('No expenses found', 'खर्च सापडला नाही');

  // Harvest screen
  String get harvestStockTitle => _t('Harvest & Stock', 'कापणी आणि साठा');
  String get addCropFirstHarvest =>
      _t('Add a crop first to record harvest', 'कापणी नोंदवण्यासाठी आधी पीक जोडा');
  String get recordHarvest => _t('Record Harvest', 'कापणी नोंदवा');
  String get harvestDate => _t('Harvest Date', 'कापणीची तारीख');
  String get qualityGrade => _t('Quality Grade', 'गुणवत्ता श्रेणी');
  String get saveHarvest => _t('Save Harvest', 'कापणी जतन करा');
  String get recordSale => _t('Record Sale', 'विक्री नोंदवा');
  String get availableStock => _t('Available stock', 'उपलब्ध साठा');
  String pricePerUnit(String u) => _t('Price (₹ per $u)', 'किंमत (₹ प्रति $u)');
  String get totalRevenueLabel => _t('Total Revenue', 'एकूण उत्पन्न');
  String get saleDate => _t('Sale Date', 'विक्रीची तारीख');
  String get buyerNameOptional =>
      _t('Buyer Name (optional)', 'खरेदीदाराचे नाव (पर्यायी)');
  String get compareWithMsp => _t('Compare with MSP', 'MSP शी तुलना करा');
  String mspPerUnit(String u) => _t('MSP (₹ per $u)', 'MSP (₹ प्रति $u)');
  String get harvested => _t('Harvested', 'कापणी झाली');
  String get sold => _t('Sold', 'विकले');
  String get inStock => _t('In Stock', 'साठ्यात');
  String get addHarvest => _t('Add Harvest', 'कापणी जोडा');
  String get sellStock => _t('Sell Stock', 'साठा विका');
  String get noHarvestsYet =>
      _t('No harvests recorded yet', 'अजून कापणी नोंदवलेली नाही');
  String get noSalesYet =>
      _t('No sales recorded yet', 'अजून विक्री नोंदवलेली नाही');
  String harvestsCount(int n) => _t('Harvests ($n)', 'कापणी ($n)');
  String salesCount(int n) => _t('Sales ($n)', 'विक्री ($n)');
  String grade(String g) => _t('Grade $g', 'श्रेणी $g');

  // Analysis screen
  String get noDataYet => _t('No data yet', 'अजून डेटा नाही');
  String get noDataSub => _t(
    'Add crops, expenses, and harvest\nto see your analysis',
    'विश्लेषण पाहण्यासाठी पिके, खर्च\nआणि कापणी डेटा जोडा',
  );
  String get overview => _t('Overview', 'आढावा');
  String get totalCrops => _t('Total Crops', 'एकूण पिके');
  String get totalInvestment => _t('Total Investment', 'एकूण गुंतवणूक');
  String get totalRevenue => _t('Total Revenue', 'एकूण उत्पन्न');
  String get netProfitLoss => _t('Net Profit/Loss', 'निव्वळ नफा/तोटा');
  String get returnOnInvestment =>
      _t('Return on Investment', 'गुंतवणुकीवर परतावा');
  String get smartInsightsLabel => _t('Smart Insights', 'स्मार्ट अंतर्दृष्टी');
  String get seasonComparison => _t('Season Comparison', 'हंगाम तुलना');
  String get seasonCol => _t('Season', 'हंगाम');
  String get revenueCol => _t('Revenue', 'उत्पन्न');
  String get expensesCol => _t('Expenses', 'खर्च');
  String get profitCol => _t('Profit', 'नफा');

  // Smart insights
  String get insightAddFirstCrop =>
      _t('Add your first crop to get started', 'सुरुवात करण्यासाठी पहिले पीक जोडा');
  String get insightAddData => _t(
    'Add expenses and harvest data to see insights',
    'अंतर्दृष्टी पाहण्यासाठी खर्च आणि कापणी डेटा जोडा',
  );
  String insightSoldBelowMsp(String cropName, String price, String msp) => _t(
    '$cropName: Sold below MSP (₹$price vs MSP ₹$msp)',
    '$cropName: MSP पेक्षा कमी किमतीत विकले (₹$price विरुद्ध MSP ₹$msp)',
  );
  String insightLaborPct(int pct) => _t(
    'Labor is $pct% of total costs — consider mechanization',
    'मजुरी एकूण खर्चाच्या $pct% आहे — यंत्रीकरणाचा विचार करा',
  );
  String insightBiggestCost(String catName, int pct, String amount) => _t(
    '$catName is your biggest cost: $pct% (₹$amount)',
    '$catName हा तुमचा सर्वात मोठा खर्च: $pct% (₹$amount)',
  );
  String insightRoiPositive(String roi) =>
      _t('ROI: $roi% — positive returns', 'ROI: $roi% — सकारात्मक परतावा');
  String insightRoiNegative(String roi) => _t(
    'ROI: $roi% — review your cost structure',
    'ROI: $roi% — तुमच्या खर्चाची रचना तपासा',
  );

  // Expense categories
  String categoryName(ExpenseCategory cat) {
    switch (cat) {
      case ExpenseCategory.landPreparation:
        return _t('Land Prep', 'जमीन तयारी');
      case ExpenseCategory.ploughing:
        return _t('Ploughing', 'नांगरणी');
      case ExpenseCategory.seeds:
        return _t('Seeds', 'बियाणे');
      case ExpenseCategory.fertilisers:
        return _t('Fertilisers', 'खते');
      case ExpenseCategory.pesticide:
        return _t('Pesticide', 'कीटकनाशक');
      case ExpenseCategory.labor:
        return _t('Labor', 'मजुरी');
      case ExpenseCategory.irrigation:
        return _t('Irrigation', 'सिंचन');
      case ExpenseCategory.machinery:
        return _t('Machinery', 'यंत्रसामग्री');
      case ExpenseCategory.transport:
        return _t('Transport', 'वाहतूक');
    }
  }

  // Yield units
  String unitName(YieldUnit u) {
    switch (u) {
      case YieldUnit.quintal:
        return _t('Quintal', 'क्विंटल');
      case YieldUnit.kg:
        return _t('Kg', 'किलो');
      case YieldUnit.tonne:
        return _t('Tonne', 'टन');
      case YieldUnit.bags:
        return _t('Bags', 'पोती');
      case YieldUnit.crateBox:
        return _t('Crate/Box', 'क्रेट/बॉक्स');
    }
  }

  // Seasons (values stored as English keys in Hive)
  String seasonName(String s) {
    switch (s) {
      case 'Kharif':
        return _t('Kharif', 'खरीप');
      case 'Rabi':
        return _t('Rabi', 'रब्बी');
      case 'Zaid':
        return _t('Zaid', 'जायद');
      case 'Summer':
        return _t('Summer', 'उन्हाळी');
      case 'Annual':
        return _t('Annual', 'वार्षिक');
      default:
        return s;
    }
  }
}
