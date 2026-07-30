import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../utils/app_strings.dart';
import '../models/crop.dart';
import '../models/expense.dart';
import '../models/harvest.dart';

class AppProvider extends ChangeNotifier {
  static const _cropsBoxName = 'crops';
  static const _expensesBoxName = 'expenses';
  static const _harvestsBoxName = 'harvest_events';
  static const _salesBoxName = 'sales';
  static const _settingsBoxName = 'settings';
  static const _localeKey = 'locale';

  final _uuid = const Uuid();

  List<Crop> _crops = [];
  List<Expense> _expenses = [];
  List<Harvest> _harvests = [];
  List<Sale> _sales = [];

  late String _locale;

  List<Crop> get crops => List.unmodifiable(_crops);
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<Harvest> get harvests => List.unmodifiable(_harvests);
  List<Sale> get sales => List.unmodifiable(_sales);

  String get locale => _locale;
  AppStrings get strings => AppStrings(_locale);

  void setLocale(String locale) {
    _locale = locale;
    Hive.box(_settingsBoxName).put(_localeKey, locale);
    notifyListeners();
  }

  AppProvider() {
    _locale = Hive.box(_settingsBoxName).get(_localeKey, defaultValue: 'mr') as String;
    _loadAll();
  }

  void _loadAll() {
    _crops = Hive.box(_cropsBoxName)
        .values
        .map((e) => Crop.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    _expenses = Hive.box(_expensesBoxName)
        .values
        .map((e) => Expense.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    _harvests = Hive.box(_harvestsBoxName)
        .values
        .map((e) => Harvest.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    _sales = Hive.box(_salesBoxName)
        .values
        .map((e) => Sale.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  String _newId() => _uuid.v4();

  // ── Crops ─────────────────────────────────────────────────────────────────

  Future<void> addCrop({
    required String name,
    String? marathiName,
    required String season,
    required double landArea,
    required DateTime sowingDate,
  }) async {
    final crop = Crop(
      id: _newId(),
      name: name,
      marathiName: marathiName,
      season: season,
      landArea: landArea,
      sowingDate: sowingDate,
      createdAt: DateTime.now(),
    );
    await Hive.box(_cropsBoxName).put(crop.id, crop.toMap());
    _crops.insert(0, crop);
    notifyListeners();
  }

  Future<void> deleteCrop(String id) async {
    await Hive.box(_cropsBoxName).delete(id);
    for (final e in _expenses.where((e) => e.cropId == id).toList()) {
      await Hive.box(_expensesBoxName).delete(e.id);
    }
    for (final h in _harvests.where((h) => h.cropId == id).toList()) {
      await Hive.box(_harvestsBoxName).delete(h.id);
    }
    for (final s in _sales.where((s) => s.cropId == id).toList()) {
      await Hive.box(_salesBoxName).delete(s.id);
    }
    _crops.removeWhere((c) => c.id == id);
    _expenses.removeWhere((e) => e.cropId == id);
    _harvests.removeWhere((h) => h.cropId == id);
    _sales.removeWhere((s) => s.cropId == id);
    notifyListeners();
  }

  // ── Expenses ──────────────────────────────────────────────────────────────

  Future<void> addExpense({
    required String cropId,
    required ExpenseCategory category,
    required double amount,
    String? description,
    required DateTime date,
  }) async {
    final expense = Expense(
      id: _newId(),
      cropId: cropId,
      category: category,
      amount: amount,
      description: description,
      date: date,
    );
    await Hive.box(_expensesBoxName).put(expense.id, expense.toMap());
    _expenses.insert(0, expense);
    notifyListeners();
  }

  Future<void> updateExpense({
    required String id,
    required String cropId,
    required ExpenseCategory category,
    required double amount,
    String? description,
    required DateTime date,
  }) async {
    final expense = Expense(
      id: id,
      cropId: cropId,
      category: category,
      amount: amount,
      description: description,
      date: date,
    );
    await Hive.box(_expensesBoxName).put(id, expense.toMap());
    final idx = _expenses.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _expenses[idx] = expense;
      _expenses.sort((a, b) => b.date.compareTo(a.date));
    }
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    await Hive.box(_expensesBoxName).delete(id);
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ── Harvests ──────────────────────────────────────────────────────────────

  Future<void> addHarvest({
    required String cropId,
    required double qty,
    required YieldUnit unit,
    required DateTime date,
    required String qualityGrade,
  }) async {
    final harvest = Harvest(
      id: _newId(),
      cropId: cropId,
      qty: qty,
      unit: unit,
      date: date,
      qualityGrade: qualityGrade,
    );
    await Hive.box(_harvestsBoxName).put(harvest.id, harvest.toMap());
    _harvests.insert(0, harvest);
    notifyListeners();
  }

  Future<void> deleteHarvest(String id) async {
    await Hive.box(_harvestsBoxName).delete(id);
    _harvests.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  // ── Sales ─────────────────────────────────────────────────────────────────

  Future<void> addSale({
    required String cropId,
    required double qty,
    required YieldUnit unit,
    required double pricePerUnit,
    required DateTime date,
    String? buyerName,
    double? msp,
  }) async {
    final sale = Sale(
      id: _newId(),
      cropId: cropId,
      qty: qty,
      unit: unit,
      pricePerUnit: pricePerUnit,
      date: date,
      buyerName: buyerName,
      msp: msp,
    );
    await Hive.box(_salesBoxName).put(sale.id, sale.toMap());
    _sales.insert(0, sale);
    notifyListeners();
  }

  Future<void> deleteSale(String id) async {
    await Hive.box(_salesBoxName).delete(id);
    _sales.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  // ── Computed helpers ──────────────────────────────────────────────────────

  List<Expense> expensesForCrop(String cropId) =>
      _expenses.where((e) => e.cropId == cropId).toList();

  double totalExpensesForCrop(String cropId) =>
      expensesForCrop(cropId).fold(0.0, (s, e) => s + e.amount);

  List<Harvest> harvestsForCrop(String cropId) =>
      _harvests.where((h) => h.cropId == cropId).toList();

  List<Sale> salesForCrop(String cropId) =>
      _sales.where((s) => s.cropId == cropId).toList();

  double totalHarvestedKg(String cropId) =>
      harvestsForCrop(cropId).fold(0.0, (s, h) => s + h.qtyInKg);

  double totalSoldKg(String cropId) =>
      salesForCrop(cropId).fold(0.0, (s, sale) => s + sale.qtyInKg);

  double stockForCropInKg(String cropId) =>
      (totalHarvestedKg(cropId) - totalSoldKg(cropId)).clamp(0, double.infinity);

  double revenueForCrop(String cropId) =>
      salesForCrop(cropId).fold(0.0, (s, sale) => s + sale.totalRevenue);

  double? profitForCrop(String cropId) {
    final cropSales = salesForCrop(cropId);
    if (cropSales.isEmpty) return null;
    return revenueForCrop(cropId) - totalExpensesForCrop(cropId);
  }

  double totalRevenue() => _sales.fold(0.0, (s, sale) => s + sale.totalRevenue);

  double totalExpenses() => _expenses.fold(0.0, (s, e) => s + e.amount);

  double netProfit() => totalRevenue() - totalExpenses();

  Map<ExpenseCategory, double> expensesByCategory({String? cropId}) {
    final src = cropId != null
        ? _expenses.where((e) => e.cropId == cropId)
        : _expenses;
    final map = <ExpenseCategory, double>{};
    for (final e in src) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  List<String> smartInsights() {
    final s = strings;
    final insights = <String>[];
    final totalExp = totalExpenses();

    for (final sale in _sales) {
      if (sale.msp != null && sale.pricePerUnit < sale.msp!) {
        final crop = _crops.where((c) => c.id == sale.cropId).firstOrNull;
        if (crop != null) {
          insights.add(s.insightSoldBelowMsp(
            crop.name,
            sale.pricePerUnit.toStringAsFixed(0),
            sale.msp!.toStringAsFixed(0),
          ));
        }
      }
    }

    if (totalExp > 0) {
      final byCat = expensesByCategory();

      final laborTotal = byCat[ExpenseCategory.labor] ?? 0;
      final laborPct = (laborTotal / totalExp * 100).round();
      if (laborPct >= 30) {
        insights.add(s.insightLaborPct(laborPct));
      }

      if (byCat.isNotEmpty) {
        final biggest =
            byCat.entries.reduce((a, b) => a.value > b.value ? a : b);
        final pct = (biggest.value / totalExp * 100).round();
        insights.add(s.insightBiggestCost(
          s.categoryName(biggest.key),
          pct,
          _fmt(biggest.value),
        ));
      }

      final roi = netProfit() / totalExp * 100;
      if (roi > 0) {
        insights.add(s.insightRoiPositive(roi.toStringAsFixed(1)));
      } else if (roi < 0) {
        insights.add(s.insightRoiNegative(roi.toStringAsFixed(1)));
      }
    }

    if (_crops.isEmpty) {
      insights.add(s.insightAddFirstCrop);
    } else if (insights.isEmpty) {
      insights.add(s.insightAddData);
    }

    return insights;
  }

  Map<String, Map<String, double>> seasonComparison() {
    final result = <String, Map<String, double>>{};
    for (final crop in _crops) {
      final s = crop.season;
      result.putIfAbsent(
          s, () => {'revenue': 0, 'expenses': 0, 'profit': 0, 'count': 0});
      final rev = revenueForCrop(crop.id);
      final exp = totalExpensesForCrop(crop.id);
      result[s]!['revenue'] = result[s]!['revenue']! + rev;
      result[s]!['expenses'] = result[s]!['expenses']! + exp;
      result[s]!['profit'] = result[s]!['revenue']! - result[s]!['expenses']!;
      result[s]!['count'] = result[s]!['count']! + 1;
    }
    return result;
  }

  static String _fmt(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}
