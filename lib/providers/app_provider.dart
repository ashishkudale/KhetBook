import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/crop.dart';
import '../models/expense.dart';
import '../models/harvest.dart';

class AppProvider extends ChangeNotifier {
  static const _cropsBoxName = 'crops';
  static const _expensesBoxName = 'expenses';
  static const _harvestsBoxName = 'harvests';

  final _uuid = const Uuid();

  List<Crop> _crops = [];
  List<Expense> _expenses = [];
  List<HarvestSale> _harvests = [];

  List<Crop> get crops => List.unmodifiable(_crops);
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<HarvestSale> get harvests => List.unmodifiable(_harvests);

  AppProvider() {
    _loadAll();
  }

  void _loadAll() {
    final cropsBox = Hive.box(_cropsBoxName);
    final expensesBox = Hive.box(_expensesBoxName);
    final harvestsBox = Hive.box(_harvestsBoxName);

    _crops = cropsBox.values
        .map((e) => Crop.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    _expenses = expensesBox.values
        .map((e) => Expense.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    _harvests = harvestsBox.values
        .map((e) => HarvestSale.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.harvestDate.compareTo(a.harvestDate));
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
    _crops.removeWhere((c) => c.id == id);
    _expenses.removeWhere((e) => e.cropId == id);
    _harvests.removeWhere((h) => h.cropId == id);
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

  Future<void> deleteExpense(String id) async {
    await Hive.box(_expensesBoxName).delete(id);
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ── Harvests ──────────────────────────────────────────────────────────────

  Future<void> addHarvest({
    required String cropId,
    required double yieldQty,
    required YieldUnit yieldUnit,
    required DateTime harvestDate,
    required String qualityGrade,
    required double salePrice,
    String? buyerName,
    double? msp,
  }) async {
    final harvest = HarvestSale(
      id: _newId(),
      cropId: cropId,
      yieldQty: yieldQty,
      yieldUnit: yieldUnit,
      harvestDate: harvestDate,
      qualityGrade: qualityGrade,
      salePrice: salePrice,
      buyerName: buyerName,
      msp: msp,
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

  // ── Computed helpers ──────────────────────────────────────────────────────

  List<Expense> expensesForCrop(String cropId) =>
      _expenses.where((e) => e.cropId == cropId).toList();

  double totalExpensesForCrop(String cropId) =>
      expensesForCrop(cropId).fold(0.0, (s, e) => s + e.amount);

  HarvestSale? harvestForCrop(String cropId) =>
      _harvests.where((h) => h.cropId == cropId).firstOrNull;

  double? profitForCrop(String cropId) {
    final h = harvestForCrop(cropId);
    if (h == null) return null;
    return h.totalRevenue - totalExpensesForCrop(cropId);
  }

  double totalRevenue() =>
      _harvests.fold(0.0, (s, h) => s + h.totalRevenue);

  double totalExpenses() =>
      _expenses.fold(0.0, (s, e) => s + e.amount);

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
    final insights = <String>[];
    final totalExp = totalExpenses();

    for (final h in _harvests) {
      if (h.msp != null && h.salePrice < h.msp!) {
        final crop = _crops.where((c) => c.id == h.cropId).firstOrNull;
        if (crop != null) {
          insights.add(
            '${crop.name}: Sold below MSP'
            ' (₹${h.salePrice.toStringAsFixed(0)}'
            ' vs MSP ₹${h.msp!.toStringAsFixed(0)})',
          );
        }
      }
    }

    if (totalExp > 0) {
      final byCat = expensesByCategory();

      final laborTotal = byCat[ExpenseCategory.labor] ?? 0;
      final laborPct = (laborTotal / totalExp * 100).round();
      if (laborPct >= 30) {
        insights.add(
            'Labor is $laborPct% of total costs — consider mechanization');
      }

      if (byCat.isNotEmpty) {
        final biggest =
            byCat.entries.reduce((a, b) => a.value > b.value ? a : b);
        final pct = (biggest.value / totalExp * 100).round();
        insights.add(
          '${biggest.key.displayName} is your biggest cost: $pct%'
          ' (₹${_fmt(biggest.value)})',
        );
      }

      final roi = netProfit() / totalExp * 100;
      if (roi > 0) {
        insights.add('ROI: ${roi.toStringAsFixed(1)}% — positive returns');
      } else if (roi < 0) {
        insights.add(
            'ROI: ${roi.toStringAsFixed(1)}% — review your cost structure');
      }
    }

    if (_crops.isEmpty) {
      insights.add('Add your first crop to get started');
    } else if (insights.isEmpty) {
      insights.add('Add expenses and harvest data to see insights');
    }

    return insights;
  }

  Map<String, Map<String, double>> seasonComparison() {
    final result = <String, Map<String, double>>{};
    for (final crop in _crops) {
      final s = crop.season;
      result.putIfAbsent(
          s, () => {'revenue': 0, 'expenses': 0, 'profit': 0, 'count': 0});
      final rev = harvestForCrop(crop.id)?.totalRevenue ?? 0;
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
